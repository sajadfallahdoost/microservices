from django.urls import path
from . import views

urlpatterns = [
    path('health/', views.health_check, name='health'),
    path('invoices/generate/', views.generate_invoice, name='generate-invoice'),
    path('invoices/', views.InvoiceListView.as_view(), name='invoice-list'),
    path('invoices/<str:invoice_number>/', views.InvoiceDetailView.as_view(), name='invoice-detail'),
]

