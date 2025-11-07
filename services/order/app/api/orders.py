from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from app.database import db_manager, redis_manager, rabbitmq_manager
from app.models import Order, OrderItem, Cart, CartItem
from app.schemas import (
    OrderCreate, OrderResponse, OrderUpdate,
    CartItemCreate, CartResponse
)

router = APIRouter()

@router.get("/internal/health")
def health_check():
    return {"status": "ok"}

# Cart endpoints
@router.get("/carts/{user_id}", response_model=CartResponse)
def get_cart(user_id: str):
    cart_data = redis_manager.get_cart(user_id)
    if not cart_data:
        return CartResponse(user_id=user_id, items=[])
    return CartResponse(**cart_data)

@router.post("/carts/{user_id}/items")
def add_to_cart(user_id: str, item: CartItemCreate):
    cart_data = redis_manager.get_cart(user_id)
    if not cart_data:
        cart_data = {"user_id": user_id, "items": []}
    
    # Check if item already exists
    for existing_item in cart_data["items"]:
        if existing_item["product_id"] == item.product_id:
            existing_item["quantity"] += item.quantity
            redis_manager.save_cart(user_id, cart_data)
            return {"message": "Item quantity updated"}
    
    # Add new item
    cart_data["items"].append(item.dict())
    redis_manager.save_cart(user_id, cart_data)
    return {"message": "Item added to cart"}

@router.delete("/carts/{user_id}/items/{product_id}")
def remove_from_cart(user_id: str, product_id: str):
    cart_data = redis_manager.get_cart(user_id)
    if not cart_data:
        raise HTTPException(status_code=404, detail="Cart not found")
    
    cart_data["items"] = [item for item in cart_data["items"] if item["product_id"] != product_id]
    redis_manager.save_cart(user_id, cart_data)
    return {"message": "Item removed from cart"}

@router.delete("/carts/{user_id}")
def clear_cart(user_id: str):
    redis_manager.clear_cart(user_id)
    return {"message": "Cart cleared"}

# Order endpoints
@router.post("/orders", response_model=OrderResponse, status_code=status.HTTP_201_CREATED)
def create_order(order_data: OrderCreate, db: Session = Depends(db_manager.get_db)):
    # Calculate total amount
    total_amount = sum(item.quantity * item.unit_price for item in order_data.items)
    
    # Create order
    order = Order(
        user_id=order_data.user_id,
        total_amount=total_amount
    )
    db.add(order)
    db.flush()  # Get the order ID
    
    # Create order items
    for item_data in order_data.items:
        order_item = OrderItem(
            order_id=order.id,
            product_id=item_data.product_id,
            product_name=item_data.product_name,
            quantity=item_data.quantity,
            unit_price=item_data.unit_price
        )
        db.add(order_item)
    
    db.commit()
    db.refresh(order)
    
    # Publish order created event
    order_dict = {
        "order_id": order.id,
        "user_id": order.user_id,
        "total_amount": order.total_amount,
        "items": [
            {
                "product_id": item.product_id,
                "quantity": item.quantity,
                "unit_price": item.unit_price
            }
            for item in order.items
        ]
    }
    rabbitmq_manager.publish_order_event("created", order_dict)
    
    # Clear user's cart
    redis_manager.clear_cart(order_data.user_id)
    
    return order

@router.get("/orders/{order_id}", response_model=OrderResponse)
def get_order(order_id: str, db: Session = Depends(db_manager.get_db)):
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")
    return order

@router.get("/orders", response_model=List[OrderResponse])
def list_orders(user_id: str = None, db: Session = Depends(db_manager.get_db)):
    query = db.query(Order)
    if user_id:
        query = query.filter(Order.user_id == user_id)
    orders = query.order_by(Order.created_at.desc()).all()
    return orders

@router.patch("/orders/{order_id}", response_model=OrderResponse)
def update_order(order_id: str, order_update: OrderUpdate, db: Session = Depends(db_manager.get_db)):
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")
    
    if order_update.status:
        old_status = order.status
        order.status = order_update.status.value
        db.commit()
        
        # Publish status change event
        order_dict = {
            "order_id": order.id,
            "user_id": order.user_id,
            "old_status": old_status,
            "new_status": order.status
        }
        rabbitmq_manager.publish_order_event("status_changed", order_dict)
    
    return order

@router.delete("/orders/{order_id}")
def cancel_order(order_id: str, db: Session = Depends(db_manager.get_db)):
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")
    
    if order.status in ["shipped", "delivered"]:
        raise HTTPException(status_code=400, detail="Cannot cancel shipped or delivered orders")
    
    order.status = "cancelled"
    db.commit()
    
    # Publish cancellation event
    order_dict = {
        "order_id": order.id,
        "user_id": order.user_id,
        "total_amount": order.total_amount
    }
    rabbitmq_manager.publish_order_event("cancelled", order_dict)
    
    return {"message": "Order cancelled"}
