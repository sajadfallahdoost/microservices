from django.contrib import admin
from .models import Invoice, InvoiceItem


class InvoiceItemInline(admin.TabularInline):
    model = InvoiceItem
    extra = 0
    readonly_fields = ['line_total', 'created_at']
    fields = ['product_id', 'product_name', 'quantity', 'unit_price', 'line_total']


@admin.register(Invoice)
class InvoiceAdmin(admin.ModelAdmin):
    list_display = ['invoice_number', 'order_id', 'user_name', 'total_amount', 
                    'status', 'created_at']
    list_filter = ['status', 'created_at', 'order_status']
    search_fields = ['invoice_number', 'order_id', 'user_id', 'user_name', 'user_email']
    readonly_fields = ['invoice_number', 'created_at', 'updated_at']
    inlines = [InvoiceItemInline]
    
    fieldsets = (
        ('Invoice Information', {
            'fields': ('invoice_number', 'order_id', 'status')
        }),
        ('User Information', {
            'fields': ('user_id', 'user_name', 'user_email')
        }),
        ('Order Information', {
            'fields': ('order_status', 'order_date')
        }),
        ('Financial Details', {
            'fields': ('subtotal', 'tax', 'total_amount')
        }),
        ('Timestamps', {
            'fields': ('created_at', 'updated_at'),
            'classes': ('collapse',)
        }),
    )


@admin.register(InvoiceItem)
class InvoiceItemAdmin(admin.ModelAdmin):
    list_display = ['id', 'invoice', 'product_name', 'quantity', 'unit_price', 'line_total']
    list_filter = ['invoice__status', 'created_at']
    search_fields = ['product_id', 'product_name', 'invoice__invoice_number']
    readonly_fields = ['line_total', 'created_at']

