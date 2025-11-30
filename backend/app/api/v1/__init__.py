from flask import Blueprint
from flask_restx import Namespace

api_bp = Blueprint('api_v1', __name__)

# Register route modules
from app.api.v1.products import products_bp, products_ns
from app.api.v1.qr_codes import qr_bp, qr_codes_ns
from app.api.v1.lov import lov_bp, lov_ns
from app.api.v1.forms import forms_bp, forms_ns
from app.api.v1.applications import applications_bp, applications_ns

api_bp.register_blueprint(products_bp, url_prefix='/products')
api_bp.register_blueprint(qr_bp, url_prefix='/qr-codes')
api_bp.register_blueprint(lov_bp, url_prefix='/lov')
api_bp.register_blueprint(forms_bp, url_prefix='/forms')
api_bp.register_blueprint(applications_bp, url_prefix='/products')

# Export namespaces for Swagger
__all__ = ['products_ns', 'qr_codes_ns', 'lov_ns', 'forms_ns', 'applications_ns']
