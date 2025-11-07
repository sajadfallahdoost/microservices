from rest_framework import serializers
from .models import Invoice, InvoiceItem


class InvoiceItemSerializer(serializers.ModelSerializer):
    """Serializer for invoice items"""
    
    class Meta:
        model = InvoiceItem
        fields = [
            'id', 'product_id', 'product_name', 'product_description',
            'quantity', 'unit_price', 'line_total', 'created_at'
        ]
        read_only_fields = ['id', 'line_total', 'created_at']


class InvoiceSerializer(serializers.ModelSerializer):
    """Serializer for invoices"""
    
    items = InvoiceItemSerializer(many=True, read_only=True)
    
    class Meta:
        model = Invoice
        fields = [
            'id', 'invoice_number', 'order_id', 'user_id', 'user_name', 
            'user_email', 'order_status', 'order_date', 'subtotal', 'tax',
            'total_amount', 'status', 'items', 'created_at', 'updated_at'
        ]
        read_only_fields = [
            'id', 'invoice_number', 'created_at', 'updated_at'
        ]


class InvoiceCreateSerializer(serializers.Serializer):
    """Serializer for creating an invoice"""
    
    order_id = serializers.CharField(required=True, help_text="Order ID to generate invoice for")
    
    def validate_order_id(self, value):
        """Validate order_id is not empty"""
        if not value or not value.strip():
            raise serializers.ValidationError("Order ID cannot be empty")
        return value.strip()

