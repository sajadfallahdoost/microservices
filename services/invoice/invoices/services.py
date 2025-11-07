"""Service layer for external API calls and business logic"""
import requests
from django.conf import settings
from decimal import Decimal
from typing import Dict, Any, Optional
import logging

logger = logging.getLogger(__name__)


class ExternalServiceException(Exception):
    """Exception for external service errors"""
    pass


class InvoiceService:
    """Service to handle invoice generation by calling external services"""
    
    TAX_RATE = Decimal('0.10')  # 10% tax rate
    
    def __init__(self):
        self.auth_service_url = settings.AUTH_SERVICE_URL
        self.order_service_url = settings.ORDER_SERVICE_URL
        self.product_service_url = settings.PRODUCT_SERVICE_URL
    
    def get_order_details(self, order_id: str) -> Dict[str, Any]:
        """
        Call Order Service to get order details
        """
        try:
            url = f"{self.order_service_url}/api/orders/{order_id}"
            logger.info(f"Calling Order Service: {url}")
            
            response = requests.get(url, timeout=10)
            response.raise_for_status()
            
            order_data = response.json()
            logger.info(f"Order data received: {order_data}")
            
            # Validate order status
            if order_data.get('status') != 'delivered':
                raise ExternalServiceException(
                    f"Cannot generate invoice. Order status is '{order_data.get('status')}', "
                    "but must be 'delivered'"
                )
            
            return order_data
            
        except requests.exceptions.RequestException as e:
            logger.error(f"Error calling Order Service: {str(e)}")
            raise ExternalServiceException(f"Failed to fetch order details: {str(e)}")
    
    def get_user_details(self, user_id: str, auth_token: Optional[str] = None) -> Dict[str, Any]:
        """
        Call Auth Service to get user details
        Note: In production, you might need authentication token
        """
        try:
            # For simplicity, we'll try to get user info from a public endpoint
            # In production, you'd need proper authentication
            url = f"{self.auth_service_url}/api/users/{user_id}"
            logger.info(f"Calling Auth Service: {url}")
            
            headers = {}
            if auth_token:
                headers['Authorization'] = f'Bearer {auth_token}'
            
            response = requests.get(url, headers=headers, timeout=10)
            
            # If endpoint doesn't exist or requires auth, return basic info
            if response.status_code == 404 or response.status_code == 401:
                logger.warning(f"Could not fetch user details, using user_id: {user_id}")
                return {
                    'id': user_id,
                    'username': f'user_{user_id}',
                    'email': f'user_{user_id}@example.com'
                }
            
            response.raise_for_status()
            user_data = response.json()
            logger.info(f"User data received: {user_data}")
            
            return user_data
            
        except requests.exceptions.RequestException as e:
            logger.warning(f"Error calling Auth Service: {str(e)}, using fallback")
            # Return fallback user info
            return {
                'id': user_id,
                'username': f'user_{user_id}',
                'email': f'user_{user_id}@example.com'
            }
    
    def get_product_details(self, product_id: str) -> Dict[str, Any]:
        """
        Call Product Service to get product details
        """
        try:
            url = f"{self.product_service_url}/api/products/{product_id}"
            logger.info(f"Calling Product Service: {url}")
            
            response = requests.get(url, timeout=10)
            response.raise_for_status()
            
            product_data = response.json()
            logger.info(f"Product data received: {product_data}")
            
            return product_data
            
        except requests.exceptions.RequestException as e:
            logger.warning(f"Error calling Product Service for {product_id}: {str(e)}")
            # Return basic info if product service fails
            return {
                'id': product_id,
                'name': f'Product {product_id}',
                'description': 'Product details unavailable'
            }
    
    def calculate_invoice_amounts(self, order_items: list) -> Dict[str, Decimal]:
        """
        Calculate subtotal, tax, and total amount
        """
        subtotal = Decimal('0')
        
        for item in order_items:
            quantity = Decimal(str(item.get('quantity', 0)))
            unit_price = Decimal(str(item.get('unit_price', 0)))
            subtotal += quantity * unit_price
        
        tax = subtotal * self.TAX_RATE
        total = subtotal + tax
        
        return {
            'subtotal': subtotal.quantize(Decimal('0.01')),
            'tax': tax.quantize(Decimal('0.01')),
            'total': total.quantize(Decimal('0.01'))
        }
    
    def generate_invoice_data(self, order_id: str, auth_token: Optional[str] = None) -> Dict[str, Any]:
        """
        Main method to generate invoice data by calling all external services
        """
        logger.info(f"Starting invoice generation for order: {order_id}")
        
        # Step 1: Get order details
        order_data = self.get_order_details(order_id)
        
        # Step 2: Get user details
        user_id = order_data.get('user_id')
        user_data = self.get_user_details(user_id, auth_token)
        
        # Step 3: Get product details for each item in the order
        order_items = order_data.get('items', [])
        enriched_items = []
        
        for item in order_items:
            product_id = item.get('product_id')
            product_data = self.get_product_details(product_id)
            
            enriched_item = {
                'product_id': product_id,
                'product_name': item.get('product_name', product_data.get('name', 'Unknown')),
                'product_description': product_data.get('description', ''),
                'quantity': item.get('quantity'),
                'unit_price': item.get('unit_price'),
            }
            enriched_items.append(enriched_item)
        
        # Step 4: Calculate amounts
        amounts = self.calculate_invoice_amounts(order_items)
        
        # Step 5: Compile invoice data
        invoice_data = {
            'order_id': order_id,
            'user_id': user_data.get('id'),
            'user_name': user_data.get('username', 'Unknown'),
            'user_email': user_data.get('email', 'unknown@example.com'),
            'order_status': order_data.get('status'),
            'order_date': order_data.get('created_at'),
            'subtotal': amounts['subtotal'],
            'tax': amounts['tax'],
            'total_amount': amounts['total'],
            'items': enriched_items,
        }
        
        logger.info(f"Invoice data generated successfully for order: {order_id}")
        return invoice_data

