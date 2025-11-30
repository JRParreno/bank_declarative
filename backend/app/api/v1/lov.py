from flask import Blueprint, jsonify, request
from flask_cors import cross_origin
from flask_restx import Namespace, Resource, fields
from app.api.v1.lov_service import LOVService

lov_bp = Blueprint('lov', __name__)
lov_ns = Namespace('lov', description='List of Values (LOV) operations')
lov_service = LOVService()

# Swagger models
lov_option_model = lov_ns.model('LOVOption', {
    'value': fields.String(required=True, description='Option value'),
    'label': fields.String(required=True, description='Option label'),
})

lov_response_model = lov_ns.model('LOVResponse', {
    'success': fields.Boolean(required=True),
    'data': fields.List(fields.Nested(lov_option_model)),
})


# Swagger/RESTX endpoints
@lov_ns.route('/<string:lov_name>')
@lov_ns.param('lov_name', 'LOV name (e.g., marital_status, cities, barangays)')
@lov_ns.param('region_code', 'Region code (for cities)', _in='query')
@lov_ns.param('city_code', 'City code (for barangays)', _in='query')
class LOVResource(Resource):
    @lov_ns.doc('get_lov', params={
        'region_code': 'Region code - required for cities LOV',
        'city_code': 'City code - required for barangays LOV'
    })
    @lov_ns.marshal_with(lov_response_model)
    def get(self, lov_name):
        """Get List of Values by name with optional dependencies"""
        try:
            # Get dependency parameters from query string
            dependencies = {}
            for key, value in request.args.items():
                dependencies[key] = value
            
            lov_data = lov_service.get_lov(lov_name, dependencies)
            
            if lov_data is not None:
                return {
                    'success': True,
                    'data': lov_data
                }, 200
            else:
                lov_ns.abort(404, f'LOV "{lov_name}" not found')
        except Exception as e:
            lov_ns.abort(500, str(e))


# Legacy blueprint endpoints
@lov_bp.route('/<lov_name>', methods=['GET', 'OPTIONS'])
@cross_origin()
def get_lov(lov_name):
    """Get List of Values by name with optional dependencies"""
    if request.method == 'OPTIONS':
        return jsonify({}), 200
    
    try:
        # Get dependency parameters from query string
        dependencies = {}
        for key, value in request.args.items():
            dependencies[key] = value
        
        lov_data = lov_service.get_lov(lov_name, dependencies)
        
        if lov_data is not None:
            return jsonify({
                'success': True,
                'data': lov_data
            }), 200
        else:
            return jsonify({
                'success': False,
                'message': f'LOV "{lov_name}" not found'
            }), 404
    except Exception as e:
        return jsonify({
            'success': False,
            'message': str(e)
        }), 500
