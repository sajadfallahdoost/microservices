from fastapi import APIRouter, Depends, HTTPException, Request
from fastapi.responses import HTMLResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session
from typing import List
from pathlib import Path
from app.database import db_manager
from app.models import Order, OrderItem
from app.schemas import OrderResponse

router = APIRouter()

# Templates directory - use absolute path
# From app/admin.py: app/ -> services/order/ -> templates/
templates_dir = Path(__file__).parent.parent / "templates"
if not templates_dir.exists():
    # Fallback: try app/templates
    templates_dir = Path(__file__).parent / "templates"
templates = Jinja2Templates(directory=str(templates_dir))

@router.get("/", response_class=HTMLResponse)
async def admin_dashboard(request: Request):
    """Admin dashboard main page"""
    db = next(db_manager.get_db())
    try:
        # Get statistics
        total_orders = db.query(Order).count()
        pending_orders = db.query(Order).filter(Order.status == "pending").count()
        confirmed_orders = db.query(Order).filter(Order.status == "confirmed").count()
        shipped_orders = db.query(Order).filter(Order.status == "shipped").count()
        delivered_orders = db.query(Order).filter(Order.status == "delivered").count()
        cancelled_orders = db.query(Order).filter(Order.status == "cancelled").count()
        
        # Get recent orders
        recent_orders = db.query(Order).order_by(Order.created_at.desc()).limit(10).all()
        
        stats = {
            "total_orders": total_orders,
            "pending_orders": pending_orders,
            "confirmed_orders": confirmed_orders,
            "shipped_orders": shipped_orders,
            "delivered_orders": delivered_orders,
            "cancelled_orders": cancelled_orders,
            "recent_orders": recent_orders
        }
        
        return templates.TemplateResponse("admin/dashboard.html", {
            "request": request,
            "stats": stats
        })
    finally:
        db.close()

@router.get("/orders", response_class=HTMLResponse)
async def admin_orders(request: Request, status: str = None, page: int = 1):
    """Admin orders list page"""
    db = next(db_manager.get_db())
    try:
        query = db.query(Order)
        
        if status:
            query = query.filter(Order.status == status)
        
        # Pagination
        per_page = 20
        total = query.count()
        orders = query.order_by(Order.created_at.desc()).offset((page - 1) * per_page).limit(per_page).all()
        
        total_pages = (total + per_page - 1) // per_page
        
        return templates.TemplateResponse("admin/orders.html", {
            "request": request,
            "orders": orders,
            "current_page": page,
            "total_pages": total_pages,
            "current_status": status,
            "statuses": ["pending", "confirmed", "shipped", "delivered", "cancelled"]
        })
    finally:
        db.close()

@router.get("/orders/{order_id}", response_class=HTMLResponse)
async def admin_order_detail(request: Request, order_id: str):
    """Admin order detail page"""
    db = next(db_manager.get_db())
    try:
        order = db.query(Order).filter(Order.id == order_id).first()
        if not order:
            raise HTTPException(status_code=404, detail="Order not found")
        
        return templates.TemplateResponse("admin/order_detail.html", {
            "request": request,
            "order": order
        })
    finally:
        db.close()

@router.post("/orders/{order_id}/status", response_class=HTMLResponse)
async def update_order_status(request: Request, order_id: str):
    """Update order status"""
    db = next(db_manager.get_db())
    try:
        order = db.query(Order).filter(Order.id == order_id).first()
        if not order:
            raise HTTPException(status_code=404, detail="Order not found")
        
        form_data = await request.form()
        new_status = form_data.get("status")
        
        if new_status not in ["pending", "confirmed", "shipped", "delivered", "cancelled"]:
            raise HTTPException(status_code=400, detail="Invalid status")
        
        old_status = order.status
        order.status = new_status
        db.commit()
        db.refresh(order)
        
        from app.database import rabbitmq_manager
        # Publish status change event
        order_dict = {
            "order_id": order.id,
            "user_id": order.user_id,
            "old_status": old_status,
            "new_status": new_status
        }
        try:
            rabbitmq_manager.publish_order_event("status_changed", order_dict)
        except:
            pass  # Don't fail if RabbitMQ is not available
        
        return templates.TemplateResponse("admin/order_detail.html", {
            "request": request,
            "order": order,
            "message": f"Order status updated to {new_status}"
        })
    finally:
        db.close()

