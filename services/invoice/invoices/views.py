from rest_framework import status, generics, permissions
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from drf_yasg import openapi
from drf_yasg.utils import swagger_auto_schema
from django.db import transaction
from .models import Invoice, InvoiceItem
from .serializers import (
    InvoiceSerializer, InvoiceCreateSerializer, InvoiceItemSerializer
)
from .services import InvoiceService, ExternalServiceException
import logging

logger = logging.getLogger(__name__)


class InvoiceListView(generics.ListAPIView):
    """
    List all invoices
    Optional query parameters:
    - user_id: filter by user
    - order_id: filter by order
    """
    serializer_class = InvoiceSerializer
    permission_classes = [permissions.AllowAny]
    
    def get_queryset(self):
        queryset = Invoice.objects.all()
        
        user_id = self.request.query_params.get('user_id')
        if user_id:
            queryset = queryset.filter(user_id=user_id)
        
        order_id = self.request.query_params.get('order_id')
        if order_id:
            queryset = queryset.filter(order_id=order_id)
        
        return queryset
    
    @swagger_auto_schema(
        operation_description="List all invoices with optional filters",
        manual_parameters=[
            openapi.Parameter('user_id', openapi.IN_QUERY, 
                            description="Filter by user ID", type=openapi.TYPE_STRING),
            openapi.Parameter('order_id', openapi.IN_QUERY, 
                            description="Filter by order ID", type=openapi.TYPE_STRING),
        ],
        responses={200: InvoiceSerializer(many=True)}
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)


class InvoiceDetailView(generics.RetrieveAPIView):
    """
    Retrieve a specific invoice by ID or invoice number
    """
    serializer_class = InvoiceSerializer
    permission_classes = [permissions.AllowAny]
    lookup_field = 'invoice_number'
    queryset = Invoice.objects.all()
    
    @swagger_auto_schema(
        operation_description="Get invoice details by invoice number",
        responses={
            200: InvoiceSerializer(),
            404: "Invoice not found"
        }
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)


@swagger_auto_schema(
    method='get',
    operation_description="""
    Generate invoice for a delivered order.
    
    This endpoint:
    1. Calls Order Service to verify order is delivered
    2. Calls Auth Service to get user details
    3. Calls Product Service to get product details for each item
    4. Creates and returns an invoice with all combined information
    
    The invoice is generated and saved in the database.
    """,
    manual_parameters=[
        openapi.Parameter(
            'order_id', 
            openapi.IN_QUERY,
            description="Order ID to generate invoice for (must be delivered)", 
            type=openapi.TYPE_STRING,
            required=True
        ),
    ],
    responses={
        200: openapi.Response('Invoice generated successfully', InvoiceSerializer),
        400: openapi.Response('Bad request - order not delivered or invalid'),
        404: openapi.Response('Order not found'),
        500: openapi.Response('Service error'),
    }
)
@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def generate_invoice(request):
    """
    GET endpoint to generate invoice for a delivered order
    Query parameter: order_id (required)
    """
    order_id = request.query_params.get('order_id')
    
    if not order_id:
        return Response(
            {'error': 'order_id query parameter is required'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Check if invoice already exists for this order
    existing_invoice = Invoice.objects.filter(order_id=order_id).first()
    if existing_invoice:
        logger.info(f"Invoice already exists for order {order_id}: {existing_invoice.invoice_number}")
        return Response(
            InvoiceSerializer(existing_invoice).data,
            status=status.HTTP_200_OK
        )
    
    try:
        # Initialize invoice service
        invoice_service = InvoiceService()
        
        # Get auth token if provided
        auth_token = None
        auth_header = request.headers.get('Authorization')
        if auth_header and auth_header.startswith('Bearer '):
            auth_token = auth_header.split(' ')[1]
        
        # Generate invoice data by calling external services
        logger.info(f"Generating invoice for order: {order_id}")
        invoice_data = invoice_service.generate_invoice_data(order_id, auth_token)
        
        # Create invoice in database
        with transaction.atomic():
            # Create invoice
            invoice = Invoice.objects.create(
                order_id=invoice_data['order_id'],
                user_id=invoice_data['user_id'],
                user_name=invoice_data['user_name'],
                user_email=invoice_data['user_email'],
                order_status=invoice_data['order_status'],
                order_date=invoice_data['order_date'],
                subtotal=invoice_data['subtotal'],
                tax=invoice_data['tax'],
                total_amount=invoice_data['total_amount'],
                status='issued'
            )
            
            # Generate invoice number
            invoice.invoice_number = invoice.generate_invoice_number()
            invoice.save()
            
            # Create invoice items
            for item_data in invoice_data['items']:
                InvoiceItem.objects.create(
                    invoice=invoice,
                    product_id=item_data['product_id'],
                    product_name=item_data['product_name'],
                    product_description=item_data['product_description'],
                    quantity=item_data['quantity'],
                    unit_price=item_data['unit_price']
                )
        
        logger.info(f"Invoice created successfully: {invoice.invoice_number}")
        
        # Return created invoice
        return Response(
            InvoiceSerializer(invoice).data,
            status=status.HTTP_201_CREATED
        )
    
    except ExternalServiceException as e:
        logger.error(f"External service error: {str(e)}")
        return Response(
            {'error': str(e)},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    except Exception as e:
        logger.error(f"Unexpected error generating invoice: {str(e)}", exc_info=True)
        return Response(
            {'error': f'Failed to generate invoice: {str(e)}'},
            status=status.HTTP_500_INTERNAL_SERVER_ERROR
        )


@swagger_auto_schema(
    method='get',
    responses={
        200: openapi.Response(
            'Service is healthy',
            schema=openapi.Schema(
                type=openapi.TYPE_OBJECT,
                properties={
                    'status': openapi.Schema(type=openapi.TYPE_STRING),
                    'service': openapi.Schema(type=openapi.TYPE_STRING),
                },
            ),
        ),
    },
)
@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def health_check(request):
    """Health check endpoint"""
    return Response({
        'status': 'ok',
        'service': 'invoice'
    })

