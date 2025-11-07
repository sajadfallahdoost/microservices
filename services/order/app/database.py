import redis
import pika
import json
import time
from typing import Optional
from sqlalchemy.orm import Session
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.models import Base, Order, OrderItem, Cart, CartItem
from app.schemas import OrderCreate, OrderResponse, CartItemCreate, CartResponse, OrderUpdate
import os

class DatabaseManager:
    def __init__(self):
        db_host = os.getenv("DATABASE_HOST", "postgres-order")
        db_port = os.getenv("DATABASE_PORT", "5432")
        db_name = os.getenv("DATABASE_NAME", "orders")
        db_user = os.getenv("DATABASE_USER", "order_user")
        db_password = os.getenv("DATABASE_PASSWORD", "order_password")
        
        database_url = f"postgresql://{db_user}:{db_password}@{db_host}:{db_port}/{db_name}"
        self.engine = create_engine(database_url)
        Base.metadata.create_all(bind=self.engine)
        self.SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=self.engine)
    
    def get_db(self):
        db = self.SessionLocal()
        try:
            yield db
        finally:
            db.close()

class RedisManager:
    def __init__(self):
        redis_host = os.getenv("REDIS_HOST", "redis")
        redis_port = int(os.getenv("REDIS_PORT", "6379"))
        self.redis_client = redis.Redis(host=redis_host, port=redis_port, decode_responses=True)
    
    def get_cart(self, user_id: str) -> Optional[dict]:
        cart_data = self.redis_client.get(f"cart:{user_id}")
        return json.loads(cart_data) if cart_data else None
    
    def save_cart(self, user_id: str, cart_data: dict):
        self.redis_client.set(f"cart:{user_id}", json.dumps(cart_data))
    
    def clear_cart(self, user_id: str):
        self.redis_client.delete(f"cart:{user_id}")

class RabbitMQManager:
    def __init__(self):
        self.amqp_url = os.getenv("AMQP_URL", "amqp://guest:guest@rabbitmq:5672/")
        self.connection = None
        self.channel = None
        self._connected = False
    
    def _connect(self, max_retries=30, retry_delay=2):
        """Connect to RabbitMQ with retry logic"""
        if self._connected and self.connection and not self.connection.is_closed:
            return
        
        for attempt in range(max_retries):
            try:
                self.connection = pika.BlockingConnection(pika.URLParameters(self.amqp_url))
                self.channel = self.connection.channel()
                
                # Declare exchanges
                self.channel.exchange_declare(exchange='orders', exchange_type='topic', durable=True)
                self.channel.exchange_declare(exchange='payments', exchange_type='topic', durable=True)
                
                self._connected = True
                return
            except Exception as e:
                if attempt < max_retries - 1:
                    time.sleep(retry_delay)
                else:
                    raise e
    
    def publish_order_event(self, event_type: str, order_data: dict):
        """Publish event with automatic reconnection"""
        if not self._connected or not self.connection or self.connection.is_closed:
            self._connect()
        
        routing_key = f"order.{event_type}"
        self.channel.basic_publish(
            exchange='orders',
            routing_key=routing_key,
            body=json.dumps(order_data),
            properties=pika.BasicProperties(delivery_mode=2)  # Make message persistent
        )
    
    def close(self):
        if self.connection and not self.connection.is_closed:
            self.connection.close()
        self._connected = False

# Global instances
db_manager = DatabaseManager()
redis_manager = RedisManager()
rabbitmq_manager = RabbitMQManager()  # Connection will be lazy-initialized
