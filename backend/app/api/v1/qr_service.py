"""QR Code Service - Business logic for QR code validation"""

import json
import base64


class QRService:
    """Service for validating QR codes"""
    
    def validate_qr_code(self, qr_code_data):
        """
        Validate QR code data
        Expected format: JSON string with product_id, source_type, and metadata
        Example: {"product_id": "credit_card_001", "source_type": "QR_CODE_BRANCH", "branch_id": "BR001"}
        """
        try:
            # Try to parse as JSON string
            if isinstance(qr_code_data, str):
                # Try base64 decode first
                try:
                    decoded = base64.b64decode(qr_code_data).decode('utf-8')
                    data = json.loads(decoded)
                except:
                    # If not base64, try direct JSON parse
                    data = json.loads(qr_code_data)
            else:
                data = qr_code_data
            
            product_id = data.get('product_id')
            source_type = data.get('source_type', 'QR_CODE_BRANCH')
            
            if not product_id:
                return None
            
            # Determine application source based on source_type
            if source_type == 'QR_CODE_BRANCH':
                application_source = 'QR_CODE_BRANCH'
                source_metadata = {'branch_id': data.get('branch_id')}
            elif source_type == 'QR_CODE_DIRECT_SALES':
                application_source = 'QR_CODE_DIRECT_SALES'
                source_metadata = {'sales_agent_id': data.get('sales_agent_id')}
            else:
                application_source = 'DIGITAL'
                source_metadata = {}
            
            return {
                'qr_code_id': f'qr_{product_id}_{source_type}',
                'product_id': product_id,
                'application_source': application_source,
                'source_metadata': source_metadata,
                'valid': True
            }
        except Exception as e:
            # Invalid QR code format
            return None

