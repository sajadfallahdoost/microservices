"""
WSGI config for invoice service.
"""
import os
from django.core.wsgi import get_wsgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'invoicesvc.settings')

application = get_wsgi_application()

