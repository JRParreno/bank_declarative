from flask import Blueprint, jsonify, request
from flask_cors import cross_origin
from flask_restx import Namespace, Resource, fields
from app.api.v1.qr_service import QRService

qr_bp = Blueprint('qr_codes', __name__)
qr_codes_ns = Namespace('qr-codes', description='QR Code operations')
qr_service = QRService()

# Swagger models
qr_validate_request = qr_codes_ns.model('QRValidateRequest', {
    'qr_code_data': fields.String(required=True, description='QR code data string'),
})

qr_validate_response = qr_codes_ns.model('QRValidateResponse', {
    'success': fields.Boolean(required=True),
    'data': fields.Raw(description='QR validation result'),
})


# Swagger/RESTX endpoints
@qr_codes_ns.route('/validate')
class QRCodeValidate(Resource):
    @qr_codes_ns.doc('validate_qr_code')
    @qr_codes_ns.expect(qr_validate_request)
    @qr_codes_ns.marshal_with(qr_validate_response)
    def post(self):
        """Validate QR code and return product/source information"""
        try:
            data = request.get_json()
            qr_code_data = data.get('qr_code_data') if data else None
            
            if not qr_code_data:
                qr_codes_ns.abort(400, 'qr_code_data is required')
            
            result = qr_service.validate_qr_code(qr_code_data)
            
            if result:
                return {
                    'success': True,
                    'data': result
                }, 200
            else:
                qr_codes_ns.abort(400, 'Invalid QR code')
        except Exception as e:
            qr_codes_ns.abort(500, str(e))


# Legacy blueprint endpoints
@qr_bp.route('/validate', methods=['POST', 'OPTIONS'])
@cross_origin()
def validate_qr_code():
    """Validate QR code and return product/source information"""
    if request.method == 'OPTIONS':
        return jsonify({}), 200
    
    try:
        data = request.get_json()
        qr_code_data = data.get('qr_code_data') if data else None
        
        if not qr_code_data:
            return jsonify({
                'success': False,
                'message': 'qr_code_data is required'
            }), 400
        
        result = qr_service.validate_qr_code(qr_code_data)
        
        if result:
            return jsonify({
                'success': True,
                'data': result
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': 'Invalid QR code'
            }), 400
    except Exception as e:
        return jsonify({
            'success': False,
            'message': str(e)
        }), 500
