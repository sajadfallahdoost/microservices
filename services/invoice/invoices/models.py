from django.db import models
from django.utils import timezone


class Invoice(models.Model):
    """Invoice/Factor model for delivered orders"""
    
    STATUS_CHOICES = [
        ('draft', 'Draft'),
        ('issued', 'Issued'),
        ('paid', 'Paid'),
        ('cancelled', 'Cancelled'),
    ]
    
    # Invoice details
    invoice_number = models.CharField(max_length=50, unique=True, db_index=True)
    order_id = models.CharField(max_length=100, db_index=True)
    
    # User information (cached from auth service)
    user_id = models.CharField(max_length=100)
    user_name = models.CharField(max_length=255)
    user_email = models.CharField(max_length=255)
    
    # Order information (cached from order service)
    order_status = models.CharField(max_length=50)
    order_date = models.DateTimeField()
    
    # Financial details
    subtotal = models.DecimalField(max_digits=10, decimal_places=2)
    tax = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    total_amount = models.DecimalField(max_digits=10, decimal_places=2)
    
    # Invoice status
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='issued')
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['order_id']),
            models.Index(fields=['user_id']),
            models.Index(fields=['invoice_number']),
        ]
    
    def __str__(self):
        return f"Invoice {self.invoice_number} - Order {self.order_id}"
    
    def generate_invoice_number(self):
        """Generate unique invoice number"""
        timestamp = timezone.now().strftime('%Y%m%d%H%M%S')
        return f"INV-{timestamp}-{self.order_id[:8]}"


class InvoiceItem(models.Model):
    """Individual items in an invoice"""
    
    invoice = models.ForeignKey(Invoice, related_name='items', on_delete=models.CASCADE)
    
    # Product information (cached from product service)
    product_id = models.CharField(max_length=100)
    product_name = models.CharField(max_length=255)
    product_description = models.TextField(blank=True)
    
    # Pricing
    quantity = models.IntegerField()
    unit_price = models.DecimalField(max_digits=10, decimal_places=2)
    line_total = models.DecimalField(max_digits=10, decimal_places=2)
    
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        ordering = ['id']
    
    def __str__(self):
        return f"{self.product_name} x {self.quantity}"
    
    def save(self, *args, **kwargs):
        """Calculate line total before saving"""
        self.line_total = self.quantity * self.unit_price
        super().save(*args, **kwargs)

