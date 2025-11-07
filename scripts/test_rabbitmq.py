#!/usr/bin/env python3
"""Quick script to test RabbitMQ connection from order service"""
import os
import sys

# Set environment variables if needed
os.environ.setdefault('AMQP_URL', 'amqp://guest:guest@rabbitmq-order:5672/')

try:
    import pika
    import json
    
    # Try to connect
    amqp_url = os.getenv('AMQP_URL', 'amqp://guest:guest@rabbitmq-order:5672/')
    print(f"Connecting to RabbitMQ: {amqp_url.split('@')[1] if '@' in amqp_url else amqp_url}")
    
    connection = pika.BlockingConnection(pika.URLParameters(amqp_url))
    channel = connection.channel()
    
    # Declare exchange
    channel.exchange_declare(exchange='orders', exchange_type='topic', durable=True)
    
    # Publish a test message
    test_message = {
        "test": True,
        "message": "Testing RabbitMQ connection"
    }
    channel.basic_publish(
        exchange='orders',
        routing_key='order.test',
        body=json.dumps(test_message),
        properties=pika.BasicProperties(delivery_mode=2)
    )
    
    print("✓ RabbitMQ connection successful!")
    print("✓ Exchange 'orders' declared")
    print("✓ Test message published")
    
    connection.close()
    sys.exit(0)
except Exception as e:
    print(f"✗ RabbitMQ connection failed: {e}")
    sys.exit(1)

