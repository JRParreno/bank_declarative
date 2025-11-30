# Frontend Design - Declarative Bank Application

## Overview

This document details the frontend (Flutter + BLoC + go_router) design for the declarative bank application system. The frontend dynamically renders forms and steps based on backend configuration.

---

## 1. Architecture Overview

This frontend follows **Clean Architecture** principles with clear separation of layers:
- **Domain Layer**: Entities (business objects)
- **Data Layer**: Models (extends Entity) and DTOs (Data Transfer Objects)
- **Presentation Layer**: BLoC, Screens, Widgets (uses DTOs)

### Directory Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── routes.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   └── field_renderer.dart
│   └── error/
│       └── app_exception.dart
├── domain/
│   └── entities/
│       ├── product_entity.dart
│       ├── step_entity.dart
│       ├── form_entity.dart
│       ├── field_entity.dart
│       ├── validation_rule_entity.dart
│       ├── application_entity.dart
│       ├── otp_entity.dart
│       ├── prefill_entity.dart
│       ├── status_entity.dart
│       └── lov_entity.dart
├── data/
│   ├── models/
│   │   ├── product_model.dart (extends ProductEntity)
│   │   ├── step_model.dart (extends StepEntity)
│   │   ├── form_model.dart (extends FormEntity)
│   │   ├── field_model.dart (extends FieldEntity)
│   │   ├── validation_rule_model.dart (extends ValidationRuleEntity)
│   │   ├── application_model.dart (extends ApplicationEntity)
│   │   ├── otp_model.dart (extends OtpEntity)
│   │   ├── prefill_model.dart (extends PrefillEntity)
│   │   ├── status_model.dart (extends StatusEntity)
│   │   └── lov_model.dart (extends LovEntity)
│   ├── dto/
│   │   ├── product_dto.dart
│   │   ├── step_dto.dart
│   │   ├── form_dto.dart
│   │   ├── field_dto.dart
│   │   ├── validation_rule_dto.dart
│   │   ├── application_dto.dart
│   │   ├── otp_dto.dart
│   │   ├── prefill_dto.dart
│   │   ├── status_dto.dart
│   │   ├── lov_dto.dart
│   │   └── qr_code_dto.dart
│   ├── datasources/
│   │   ├── remote/
│   │   │   ├── product_remote_datasource.dart
│   │   │   ├── application_remote_datasource.dart
│   │   │   ├── lov_remote_datasource.dart
│   │   │   ├── otp_remote_datasource.dart
│   │   │   ├── prefill_remote_datasource.dart
│   │   │   ├── status_remote_datasource.dart
│   │   │   └── qr_code_remote_datasource.dart
│   │   └── local/
│   │       └── application_local_datasource.dart
│   └── repositories/
│       ├── product_repository.dart
│       ├── application_repository.dart
│       ├── lov_repository.dart
│       ├── otp_repository.dart
│       ├── prefill_repository.dart
│       ├── status_repository.dart
│       └── qr_code_repository.dart
├── presentation/
│   ├── features/
│   │   ├── products/
│   │   │   ├── bloc/
│   │   │   │   └── product_bloc.dart
│   │   │   ├── screens/
│   │   │   │   ├── product_selection_screen.dart
│   │   │   │   └── qr_scanner_screen.dart
│   │   │   └── widgets/
│   │   │       └── product_card.dart
│   │   ├── application/
│   │   │   ├── bloc/
│   │   │   │   ├── application_bloc.dart
│   │   │   │   └── application_event.dart
│   │   │   ├── screens/
│   │   │   │   ├── application_flow_screen.dart
│   │   │   │   ├── form_step_screen.dart
│   │   │   │   ├── review_screen.dart
│   │   │   │   ├── otp_verification_screen.dart
│   │   │   │   ├── prefill_preview_screen.dart
│   │   │   │   └── decline_screen.dart
│   │   │   └── widgets/
│   │   │       ├── dynamic_form.dart
│   │   │       ├── dynamic_field.dart
│   │   │       ├── step_indicator.dart
│   │   │       ├── validation_error.dart
│   │   │       ├── lov_dropdown.dart
│   │   │       └── decline_warning_dialog.dart
│   │   └── status/
│   │       ├── bloc/
│   │       │   └── status_bloc.dart
│   │       └── screens/
│   │           ├── application_status_screen.dart
│   │           ├── status_inquiry_screen.dart
│   │           └── status_search_screen.dart
└── main.dart
```

### Clean Architecture Layers

#### Domain Layer (Entities)
Pure business objects with no external dependencies.

**Example: ProductEntity**
```dart
class ProductEntity {
  final String productId;
  final String productName;
  final String description;
  final List<StepEntity> steps;

  ProductEntity({
    required this.productId,
    required this.productName,
    required this.description,
    required this.steps,
  });
}
```

#### Data Layer (Models & DTOs)

**Models** (extends Entity) - Handle JSON serialization/deserialization
```dart
class ProductModel extends ProductEntity {
  ProductModel({
    required String productId,
    required String productName,
    required String description,
    required List<StepEntity> steps,
  }) : super(
    productId: productId,
    productName: productName,
    description: description,
    steps: steps,
  );

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: json['product_id'],
      productName: json['product_name'],
      description: json['description'],
      steps: (json['steps'] as List)
          .map((step) => StepModel.fromJson(step))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'description': description,
      'steps': steps.map((step) => (step as StepModel).toJson()).toList(),
    };
  }
}
```

**DTOs** (Data Transfer Objects) - Used by Presentation Layer
```dart
class ProductDto {
  final String productId;
  final String productName;
  final String description;
  final List<StepDto> steps;

  ProductDto({
    required this.productId,
    required this.productName,
    required this.description,
    required this.steps,
  });

  // Convert from Model/Entity to DTO
  factory ProductDto.fromEntity(ProductEntity entity) {
    return ProductDto(
      productId: entity.productId,
      productName: entity.productName,
      description: entity.description,
      steps: entity.steps.map((step) => StepDto.fromEntity(step)).toList(),
    );
  }

  // Convert from DTO to Entity (for business logic if needed)
  ProductEntity toEntity() {
    return ProductEntity(
      productId: productId,
      productName: productName,
      description: description,
      steps: steps.map((dto) => dto.toEntity()).toList(),
    );
  }
}
```

#### Presentation Layer (Uses DTOs)

**BLoC States use DTOs:**
```dart
// States
- ProductLoaded(ProductDto product)  // Uses DTO, not Entity
- ApplicationStepLoaded(StepDto step, FormDto form, Map<String, dynamic> formData)
```

**Screens and Widgets consume DTOs:**
```dart
class ProductSelectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoaded) {
          final productDto = state.product; // DTO used here
          return ProductCard(product: productDto);
        }
        return LoadingWidget();
      },
    );
  }
}
```

---

## 2. State Management (BLoC)

### ProductBloc

**Note**: All states use DTOs, not Entities or Models directly.

```dart
// States
- ProductInitial
- ProductLoading
- ProductLoaded(ProductDto product)  // Uses DTO
- ProductError(String message)

// Events
- LoadProduct(String productId, String? applicationSource, Map<String, dynamic>? sourceMetadata)
- LoadProducts()
- ScanQRCode(String qrCodeData)
```

### ApplicationBloc

**Note**: All states use DTOs, not Entities or Models directly.

```dart
// States
- ApplicationInitial
- ApplicationLoading
- ApplicationStepLoaded(StepDto step, FormDto form, Map<String, dynamic> formData)  // Uses DTOs
- ApplicationValidationError(Map<String, String> errors)
- ApplicationStepCompleted(int currentStep, int totalSteps)
- ApplicationOtpRequired(OtpDto otpDto)  // Uses DTO
- ApplicationOtpVerified(OtpVerificationDto otpVerificationDto)  // Uses DTO
- ApplicationPrefillAvailable(PrefillAvailabilityDto prefillAvailabilityDto)  // Uses DTO
- ApplicationPrefillPreview(PrefillPreviewDto prefillPreviewDto)  // Uses DTO
- ApplicationPrefillApplied(Map<String, dynamic> prefillData)
- ApplicationDeclined(DeclineDto declineDto)  // Uses DTO
- ApplicationDedupChecked(DedupDto dedupDto)  // Uses DTO
- QRCodeValidated(QRCodeValidationDto qrCodeValidationDto)  // Uses DTO
- QRCodeValidationError(String message)
- ApplicationCompleted(String applicationId)
- ApplicationError(String message)

// Events
- InitializeApplication(String productId, String? applicationSource, Map<String, dynamic>? sourceMetadata)
- ScanQRCode(String qrCodeData)
- QRCodeValidated(String qrCodeId, String productId, String applicationSource, Map<String, dynamic> sourceMetadata)
- LoadStep(int stepIndex)
- UpdateFormField(String fieldId, dynamic value)
- LoadLovOptions(String fieldId, Map<String, dynamic>? dependencies)
- CheckDeduplication(Map<String, dynamic> formData)
- ValidateCurrentStep()
- RequestOtp(String phoneNumber, String deliveryMethod)
- VerifyOtp(String otpSessionId, String otpCode)
- ResendOtp(String otpSessionId)
- CheckPrefillAvailability(Map<String, dynamic> userData)
- GetPrefillData(String selectedSource)
- ApplyPrefillData(Map<String, dynamic> prefillData)
- SkipPrefill()
- HandleDeclineResponse(DeclineDto declineDto)  // Uses DTO
- GoToNextStep()
- GoToPreviousStep()
- SubmitApplication()
```

### StatusBloc

**Note**: All states use DTOs, not Entities or Models directly.

```dart
// States
- StatusInitial
- StatusLoading
- StatusSearchResults(List<ApplicationSummaryDto> applications)  // Uses DTO
- StatusFound(ApplicationStatusDto status, StatusTimelineDto timeline)  // Uses DTOs
- StatusOtpRequired(StatusInquiryOtpDto otpDto)  // Uses DTO
- StatusOtpVerified(ApplicationStatusDto status)  // Uses DTO
- StatusError(String message)
- StatusMultipleFound(List<ApplicationSummaryDto> applications)  // Uses DTO

// Events
- SearchApplication(SearchType searchType, String searchValue, String? productId)
- SelectApplication(String applicationId)
- InitiateStatusInquiry(String applicationId, String phoneNumber, String email)
- VerifyStatusInquiryOtp(String inquirySessionId, String otpSessionId, String otpCode)
- LoadApplicationStatus(String applicationId)
- RefreshStatus(String applicationId)
```

---

## 3. Routing (go_router)

### Route Configuration

```dart
/go_router_builder.dart

final router = GoRouter(
  initialLocation: '/products',
  routes: [
    GoRoute(
      path: '/products',
      builder: (context, state) => ProductSelectionScreen(),
    ),
    GoRoute(
      path: '/products/qr-scan',
      builder: (context, state) => QRScannerScreen(),
    ),
    GoRoute(
      path: '/products/:productId/application',
      builder: (context, state) {
        final productId = state.pathParameters['productId']!;
        return ApplicationFlowScreen(productId: productId);
      },
      routes: [
        GoRoute(
          path: 'step/:stepIndex',
          builder: (context, state) {
            final productId = state.pathParameters['productId']!;
            final stepIndex = int.parse(state.pathParameters['stepIndex']!);
            return FormStepScreen(
              productId: productId,
              stepIndex: stepIndex,
            );
          },
        ),
        GoRoute(
          path: 'review',
          builder: (context, state) {
            final productId = state.pathParameters['productId']!;
            return ReviewScreen(productId: productId);
          },
        ),
        GoRoute(
          path: 'otp-verify',
          builder: (context, state) {
            final productId = state.pathParameters['productId']!;
            return OtpVerificationScreen(productId: productId);
          },
        ),
        GoRoute(
          path: 'prefill-preview',
          builder: (context, state) {
            final productId = state.pathParameters['productId']!;
            return PrefillPreviewScreen(productId: productId);
          },
        ),
      ],
    ),
    GoRoute(
      path: '/applications/status-inquiry',
      builder: (context, state) => StatusInquiryScreen(),
    ),
    GoRoute(
      path: '/applications/:applicationId/status',
      builder: (context, state) {
        final applicationId = state.pathParameters['applicationId']!;
        return ApplicationStatusScreen(applicationId: applicationId);
      },
    ),
    GoRoute(
      path: '/applications/declined',
      builder: (context, state) {
        final declineType = state.uri.queryParameters['type'] ?? 'early';
        final reason = state.uri.queryParameters['reason'] ?? '';
        return DeclineScreen(declineType: declineType, reason: reason);
      },
    ),
  ],
);
```

---

## 4. UI Components

### DynamicForm Widget

**Note**: Widgets receive DTOs from BLoC states.

```dart
class DynamicForm extends StatelessWidget {
  final FormDto formDto;  // Uses DTO
  final Map<String, dynamic> formData;
  final Function(String fieldId, dynamic value) onFieldChanged;
  final Map<String, String> validationErrors;

  Widget build(BuildContext context) {
    return Column(
      children: formDto.fields
          .map((fieldDto) => DynamicField(
                fieldDto: fieldDto,  // Pass DTO to field widget
                value: formData[fieldDto.fieldId],
                error: validationErrors[fieldDto.fieldId],
                onChanged: (value) => onFieldChanged(fieldDto.fieldId, value),
              ))
          .toList(),
    );
  }
}
```

### DynamicField Widget

**Note**: Widgets receive DTOs from BLoC states.

```dart
class DynamicField extends StatelessWidget {
  final FieldDto fieldDto;  // Uses DTO
  final dynamic value;
  final String? error;
  final Function(dynamic) onChanged;
  final Map<String, dynamic>? dependencyValues; // For LOV dependencies

  Widget build(BuildContext context) {
    switch (fieldDto.fieldType) {
      case 'text':
      case 'email':
      case 'phone':
        return _buildTextInput();
      case 'number':
        return _buildNumberInput();
      case 'date':
        return _buildDatePicker();
      case 'dropdown':
        return LovDropdown(
          fieldDto: fieldDto,  // Pass DTO
          value: value,
          error: error,
          onChanged: onChanged,
          dependencyValues: dependencyValues,
        );
      case 'file_upload':
        return _buildFileUpload();
      // ... other field types
    }
  }
}
```

### LOV Dropdown Widget

**Note**: Widgets receive DTOs from BLoC states and use Repository pattern.

```dart
class LovDropdown extends StatefulWidget {
  final FieldDto fieldDto;  // Uses DTO
  final dynamic value;
  final String? error;
  final Function(dynamic) onChanged;
  final Map<String, dynamic>? dependencyValues;

  @override
  State<LovDropdown> createState() => _LovDropdownState();
}

class _LovDropdownState extends State<LovDropdown> {
  List<LovOptionDto> _options = [];  // Uses DTO
  bool _loading = false;
  bool _enabled = true;
  late final LovRepository _lovRepository;

  @override
  void initState() {
    super.initState();
    _lovRepository = getIt<LovRepository>();
    _loadOptions();
  }

  @override
  void didUpdateWidget(LovDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload if dependencies changed
    if (_dependenciesChanged(oldWidget.dependencyValues)) {
      widget.onChanged(null); // Reset value
      _loadOptions();
    }
  }

  Future<void> _loadOptions() async {
    if (widget.fieldDto.uiConfig?.lovConfig == null) return;

    final lovConfig = widget.fieldDto.uiConfig!.lovConfig!;
    
    // Check if dependencies are met
    if (lovConfig.dependencies != null) {
      for (var dep in lovConfig.dependencies!) {
        if (dep.required && 
            (widget.dependencyValues?[dep.fieldId] == null ||
             widget.dependencyValues![dep.fieldId].toString().isEmpty)) {
          setState(() {
            _options = [];
            _enabled = false;
          });
          return;
        }
      }
    }

    setState(() => _loading = true);
    
    try {
      // Repository returns Entity, convert to DTO for presentation
      final lovEntity = await _lovRepository.getLovOptions(
        lovConfig.endpoint,
        widget.dependencyValues,
        lovConfig.dependencies,
      );
      
      // Convert Entity to DTO
      final optionsDto = lovEntity.map((entity) => LovOptionDto.fromEntity(entity)).toList();
      
      setState(() {
        _options = optionsDto;
        _loading = false;
        _enabled = true;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _enabled = false;
      });
    }
  }

  bool _dependenciesChanged(Map<String, dynamic>? oldDeps) {
    if (oldDeps == null && widget.dependencyValues == null) return false;
    if (oldDeps == null || widget.dependencyValues == null) return true;
    
    final lovConfig = widget.fieldDto.uiConfig?.lovConfig;
    if (lovConfig?.dependencies == null) return false;
    
    for (var dep in lovConfig!.dependencies!) {
      if (oldDeps[dep.fieldId] != widget.dependencyValues![dep.fieldId]) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      value: widget.value,
      items: _options.map((optionDto) => 
        DropdownMenuItem(
          value: optionDto.value,
          child: Text(optionDto.label),
        )
      ).toList(),
      onChanged: _enabled && !_loading ? widget.onChanged : null,
      decoration: InputDecoration(
        labelText: widget.fieldDto.label,
        errorText: widget.error,
      ),
    );
  }
}
```

### Prefill Preview Screen Widget

```dart
class PrefillPreviewScreen extends StatelessWidget {
  final String productId;

  Widget build(BuildContext context) {
    return BlocConsumer<ApplicationBloc, ApplicationState>(
      listener: (context, state) {
        if (state is ApplicationPrefillApplied) {
          Navigator.of(context).pop(); // Close prefill preview
          // Navigate to next step
        }
      },
      builder: (context, state) {
        if (state is ApplicationPrefillAvailable) {
          // Auto-fetch prefill data when source is selected
          context.read<ApplicationBloc>().add(
            GetPrefillData(state.selectedSource),
          );
        }

        if (state is ApplicationPrefillPreview) {
          final prefillPreviewDto = state.prefillPreviewDto;  // DTO from state
          
          return Scaffold(
            appBar: AppBar(title: Text('Prefill Information')),
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'We found your information in our system',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Source: ${prefillPreviewDto.sourceInfoDto.sourceName}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          Text(
                            '${prefillPreviewDto.filledFields.length} fields available',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'The following fields will be filled:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  SizedBox(height: 8),
                  ...prefillPreviewDto.filledFields.map((field) => 
                    Card(
                      child: ListTile(
                        leading: Icon(Icons.check_circle, color: Colors.green),
                        title: Text(field),
                      ),
                    ),
                  ),
                  if (prefillPreviewDto.existingDataOverridden > 0)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Card(
                        color: Colors.orange.shade50,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(Icons.warning, color: Colors.orange),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${prefillPreviewDto.existingDataOverridden} existing field(s) will be overridden',
                                  style: TextStyle(color: Colors.orange.shade900),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ApplicationBloc>().add(
                        ApplyPrefillData(prefillPreviewDto.prefillData),
                      );
                    },
                    child: Text('Use This Information'),
                  ),
                  SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      context.read<ApplicationBloc>().add(SkipPrefill());
                      Navigator.of(context).pop();
                    },
                    child: Text('Skip Prefill'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text('Prefill Information')),
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
```

### Status Inquiry Screen Widget

```dart
class StatusInquiryScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocConsumer<StatusBloc, StatusState>(
      listener: (context, state) {
        if (state is StatusFound || state is StatusOtpVerified) {
          // Navigate to status details screen
          // state.applicationId is accessible from StatusFound/StatusOtpVerified states
          final applicationId = (state as dynamic).applicationId ?? '';
          Navigator.of(context).pushNamed(
            '/applications/$applicationId/status',
          );
        } else if (state is StatusMultipleFound) {
          // Show application selection dialog
          _showApplicationSelectionDialog(context, state.applications);
        } else if (state is StatusOtpRequired) {
          // Navigate to OTP verification
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => StatusInquiryOtpScreen(
                inquirySessionId: state.inquirySessionId,
                otpSessionId: state.otpSessionId,
                phoneNumber: state.phoneNumber,
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is StatusLoading) {
          return Scaffold(
            appBar: AppBar(title: Text('Check Application Status')),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text('Check Application Status')),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Enter your application details to check status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SizedBox(height: 24),
                _buildSearchForm(context),
                if (state is StatusError)
                  Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Text(
                      state.message,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchForm(BuildContext context) {
    final searchTypeController = TextEditingController();
    final searchValueController = TextEditingController();

    return Column(
      children: [
        DropdownButtonFormField<SearchType>(
          decoration: InputDecoration(labelText: 'Search By'),
          items: [
            DropdownMenuItem(value: SearchType.applicationId, child: Text('Application ID')),
            DropdownMenuItem(value: SearchType.phoneNumber, child: Text('Phone Number')),
            DropdownMenuItem(value: SearchType.email, child: Text('Email')),
            DropdownMenuItem(value: SearchType.referenceNumber, child: Text('Reference Number')),
          ],
          onChanged: (value) => searchTypeController.text = value.toString(),
        ),
        SizedBox(height: 16),
        TextField(
          controller: searchValueController,
          decoration: InputDecoration(
            labelText: 'Enter search value',
            hintText: 'Enter your application ID, phone, email, or reference number',
          ),
        ),
        SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            context.read<StatusBloc>().add(
              SearchApplication(
                SearchType.values.firstWhere(
                  (e) => e.toString() == searchTypeController.text,
                ),
                searchValueController.text,
                null,
              ),
            );
          },
          child: Text('Search'),
        ),
      ],
    );
  }

  void _showApplicationSelectionDialog(
    BuildContext context,
    List<ApplicationSummaryDto> applications,  // Uses DTO
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Multiple Applications Found'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: applications.map((appDto) => ListTile(  // Uses DTO
            title: Text(appDto.productName),
            subtitle: Text('Status: ${appDto.status}'),
            trailing: Text(appDto.createdAt.toString().split(' ')[0]),
            onTap: () {
              Navigator.of(dialogContext).pop();
              context.read<StatusBloc>().add(SelectApplication(appDto.applicationId));
            },
          )).toList(),
        ),
      ),
    );
  }
}
```

### Application Status Screen Widget

```dart
class ApplicationStatusScreen extends StatelessWidget {
  final String applicationId;

  Widget build(BuildContext context) {
    return BlocBuilder<StatusBloc, StatusState>(
      builder: (context, state) {
        if (state is StatusLoading) {
          return Scaffold(
            appBar: AppBar(title: Text('Application Status')),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is StatusFound || state is StatusOtpVerified) {
          final statusDto = state.status;  // DTO from state
          final timelineDto = state.timeline;  // DTO from state

          return Scaffold(
            appBar: AppBar(title: Text('Application Status')),
            body: RefreshIndicator(
              onRefresh: () {
                context.read<StatusBloc>().add(RefreshStatus(applicationId));
                return Future.delayed(Duration(seconds: 1));
              },
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildApplicationDetailsCard(statusDto),
                    SizedBox(height: 16),
                    _buildStatusCard(statusDto),
                    SizedBox(height: 16),
                    _buildTimelineCard(timelineDto),
                    SizedBox(height: 16),
                    _buildDocumentsCard(statusDto),
                    SizedBox(height: 16),
                    _buildNextActionsCard(statusDto),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text('Application Status')),
          body: Center(child: Text('Status not found')),
        );
      },
    );
  }

  Widget _buildApplicationDetailsCard(ApplicationStatusDto statusDto) {  // Uses DTO
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Application Details', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Application ID: ${statusDto.applicationId}'),
            Text('Reference Number: ${statusDto.referenceNumber ?? 'N/A'}'),
            Text('Product: ${statusDto.productName}'),
            Text('Submitted: ${_formatDate(statusDto.submittedAt)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(ApplicationStatusDto statusDto) {  // Uses DTO
    return Card(
      color: _getStatusColor(status.status),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Current Status', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(statusDto.statusLabel, style: TextStyle(fontSize: 18)),
            if (statusDto.statusMessage != null)
              Text(statusDto.statusMessage!),
            LinearProgressIndicator(value: statusDto.completionPercentage / 100),
            Text('${statusDto.completionPercentage}% Complete'),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineCard(StatusTimelineDto timelineDto) {  // Uses DTO
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Timeline', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            ...timelineDto.items.map((itemDto) => TimelineItemWidget(itemDto: itemDto)),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsCard(ApplicationStatusDto statusDto) {  // Uses DTO
    if (statusDto.documentsRequired.isEmpty && statusDto.documentsReceived.isEmpty) {
      return SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Documents', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            if (statusDto.documentsRequired.isNotEmpty) ...[
              Text('Required:'),
              ...statusDto.documentsRequired.map((doc) => Text('- $doc')),
            ],
            if (statusDto.documentsReceived.isNotEmpty) ...[
              SizedBox(height: 8),
              Text('Received:'),
              ...statusDto.documentsReceived.map((docDto) => 
                ListTile(
                  title: Text(docDto.documentName),
                  subtitle: Text('Status: ${docDto.status}'),
                  trailing: Icon(Icons.check_circle, color: Colors.green),
                )
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNextActionsCard(ApplicationStatusDto statusDto) {  // Uses DTO
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Next Steps', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            ...statusDto.nextActions.map((actionDto) => 
              Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(actionDto.message),
                    if (actionDto.estimatedTime != null)
                      Text('Estimated time: ${actionDto.estimatedTime}',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
              )
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {  // Helper method, uses primitive type
    switch (status) {
      case 'approved':
        return Colors.green.shade100;
      case 'declined':
        return Colors.red.shade100;
      case 'under_review':
        return Colors.blue.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return DateFormat('MMM dd, yyyy HH:mm').format(date);
  }
}
```

### QR Code Scanner Widget

**Note**: Requires `qr_code_scanner` or `mobile_scanner` package for Flutter.

```dart
import 'package:qr_code_scanner/qr_code_scanner.dart'; // or mobile_scanner

class QRScannerScreen extends StatefulWidget {
  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  QRViewController? _controller;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ApplicationBloc, ApplicationState>(
      listener: (context, state) {
        if (state is QRCodeValidated) {
          // Navigate to application flow with source metadata
          Navigator.of(context).pushReplacementNamed(
            '/products/${state.productId}/application',
            arguments: {
              'application_source': state.applicationSource,
              'source_metadata': state.sourceMetadata,
            },
          );
        } else if (state is ApplicationError) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text('Scan QR Code')),
          body: Column(
            children: [
              Expanded(
                flex: 5,
                child: QRView(
                  key: qrKey,
                  onQRViewCreated: _onQRViewCreated,
                  overlay: QrScannerOverlayShape(
                    borderColor: Colors.blue,
                    borderRadius: 10,
                    borderLength: 30,
                    borderWidth: 10,
                    cutOutSize: 250,
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Container(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Position the QR code within the frame',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (state is ApplicationLoading)
                        Padding(
                          padding: EdgeInsets.only(top: 16),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    _controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (scanData.code != null) {
        _controller?.pauseCamera();
        // Validate QR code
        context.read<ApplicationBloc>().add(
          ScanQRCode(scanData.code!),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
```

### Validation Engine

**Note**: Validator works with DTOs from the presentation layer.

```dart
class Validator {
  static String? validateField(
    FieldDto fieldDto,  // Uses DTO
    dynamic value,
  ) {
    if (fieldDto.isRequired && (value == null || value.toString().isEmpty)) {
      return fieldDto.validationRules
          .firstWhere((ruleDto) => ruleDto.ruleType == 'required')
          .errorMessage;
    }

    for (var ruleDto in fieldDto.validationRules) {
      final error = _validateRule(ruleDto, value);
      if (error != null) return error;
    }

    return null;
  }

  static String? _validateRule(ValidationRuleDto ruleDto, dynamic value) {  // Uses DTO
    switch (ruleDto.ruleType) {
      case 'min_length':
        if (value.toString().length < ruleDto.value) {
          return ruleDto.errorMessage;
        }
        break;
      case 'email':
        if (!_isValidEmail(value.toString())) {
          return ruleDto.errorMessage;
        }
        break;
      // ... other validation rules
    }
    return null;
  }
  
  static bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
```

---

## 5. Data Layer Implementation

### Repository Pattern

Repositories abstract data sources and convert Models/Entities to DTOs for the presentation layer.

#### ProductRepository Example

```dart
abstract class ProductRepository {
  Future<ProductEntity> getProductConfiguration(
    String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  );
  
  Future<List<ProductEntity>> getProducts();
}

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDatasource _remoteDatasource;

  ProductRepositoryImpl(this._remoteDatasource);

  @override
  Future<ProductEntity> getProductConfiguration(
    String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  ) async {
    try {
      // Datasource returns Model (which extends Entity)
      final productModel = await _remoteDatasource.getProductConfiguration(
        productId,
        applicationSource,
        sourceMetadata,
      );
      return productModel; // Model extends Entity, so can return as Entity
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: 'Failed to load product configuration');
    }
  }

  @override
  Future<List<ProductEntity>> getProducts() async {
    try {
      final productModels = await _remoteDatasource.getProducts();
      return productModels; // List<Model> extends List<Entity>
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: 'Failed to load products');
    }
  }
}
```

#### ApplicationRepository Example

```dart
abstract class ApplicationRepository {
  Future<ApplicationEntity> createApplication(
    String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  );
  
  Future<void> submitApplication(
    String applicationId,
    Map<String, dynamic> stepData,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  );
  
  Future<ApplicationStatusEntity> getApplicationStatus(String applicationId);
}

class ApplicationRepositoryImpl implements ApplicationRepository {
  final ApplicationRemoteDatasource _remoteDatasource;
  final ApplicationLocalDatasource _localDatasource;

  ApplicationRepositoryImpl(
    this._remoteDatasource,
    this._localDatasource,
  );

  @override
  Future<ApplicationEntity> createApplication(
    String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  ) async {
    try {
      final applicationModel = await _remoteDatasource.createApplication(
        productId,
        applicationSource,
        sourceMetadata,
      );
      return applicationModel;
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: 'Failed to create application');
    }
  }

  // ... other methods
}
```

### Datasource Pattern

Datasources handle API calls and convert JSON to Models.

#### ProductRemoteDatasource Example

```dart
abstract class ProductRemoteDatasource {
  Future<ProductModel> getProductConfiguration(
    String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  );
  
  Future<List<ProductModel>> getProducts();
}

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  final Dio _dio;

  ProductRemoteDatasourceImpl(this._dio);

  @override
  Future<ProductModel> getProductConfiguration(
    String productId,
    String? applicationSource,
    Map<String, dynamic>? sourceMetadata,
  ) async {
    try {
      final response = await _dio.get(
        '/api/v1/products/$productId/configuration',
        queryParameters: {
          'application_source': applicationSource,
          ...?sourceMetadata,
        },
      );
      
      // Convert JSON to Model (which extends Entity)
      return ProductModel.fromJson(response.data);
    } on DioException catch (e) {
      throw AppException(
        message: e.response?.data['message'] ?? 'Failed to load product configuration',
      );
    } catch (e) {
      throw AppException(message: 'Unexpected error occurred');
    }
  }

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _dio.get('/api/v1/products');
      return (response.data as List)
          .map((json) => ProductModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw AppException(
        message: e.response?.data['message'] ?? 'Failed to load products',
      );
    } catch (e) {
      throw AppException(message: 'Unexpected error occurred');
    }
  }
}
```

### BLoC to Repository Flow

**BLoC receives DTOs and converts Entities to DTOs for states:**

```dart
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _productRepository;

  ProductBloc(this._productRepository) : super(ProductInitial()) {
    on<LoadProduct>(_onLoadProduct);
  }

  Future<void> _onLoadProduct(
    LoadProduct event,
    Emitter<ProductState> emit,
  ) async {
    emit(ProductLoading());
    
    try {
      // Repository returns Entity
      final productEntity = await _productRepository.getProductConfiguration(
        event.productId,
        event.applicationSource,
        event.sourceMetadata,
      );
      
      // Convert Entity to DTO for presentation layer
      final productDto = ProductDto.fromEntity(productEntity);
      
      emit(ProductLoaded(productDto));
    } on AppException catch (e) {
      emit(ProductError(e.message));
    } catch (e) {
      emit(ProductError('An unexpected error occurred'));
    }
  }
}
```

### Error Handling

```dart
class AppException implements Exception {
  final String message;
  final int? statusCode;

  AppException({
    required this.message,
    this.statusCode,
  });
}

// Usage in BLoC
try {
  final entity = await _repository.getData();
  final dto = Dto.fromEntity(entity);
  emit(SuccessState(dto));
} on AppException catch (e) {
  emit(ErrorState(e.message));
}
```

---

## 6. Frontend Responsibilities

### UI Rendering
- Dynamically render forms based on configuration
- Handle field dependencies (cascading dropdowns)
- Display validation errors
- Show loading states

### State Management
- Manage application flow state
- Handle form data persistence
- Manage OTP retry logic (3 minutes timer, max 3 attempts)
- Handle decline scenarios and user choices
- Manage prefill preview and user acceptance

### Navigation
- Navigate between steps
- Handle conditional step skipping
- Navigate based on decline scenarios
- Navigate based on dedup results (resumption flow or status inquiry)

### User Experience
- Show friendly decline warnings
- Display prefill preview dialog
- Handle OTP resend timer
- Show QR code scanning interface
- Display status inquiry screens

### Data Handling
- Store application source and metadata
- Include source in submission payload
- Handle form data persistence (local storage)
- Manage LOV data caching

---

## 7. Frontend Implementation Notes

### OTP Retry Logic (Frontend)

- Display resend button with countdown timer (3 minutes)
- Track attempts locally
- Disable resend button during countdown
- Show lockout message if max attempts reached
- Handle OTP lock state from backend

### Dedup Handling

- After dedup check, handle backend response:
  - If `redirect_to: "resumption_flow"` → Navigate to resumption screen
  - If `redirect_to: "status_inquiry"` → Navigate to status inquiry screen
  - If duplicate but blocking → Show error, prevent progression
  - If duplicate but not blocking → Show warning, allow progression

### Prefill Handling

- Backend automatically selects source (PRIME > TU > DEPO)
- Frontend receives `selected_source` in response
- Show preview dialog with source information
- User can only accept or skip (cannot choose different source)
- Apply prefill data to form fields on acceptance

### QR Code Handling

- Scan QR code
- Extract QR code data
- Validate with backend
- Store application source and metadata
- Pass source through application flow
- Include in submission payload

### Error Handling

- Display user-friendly error messages
- Handle network errors gracefully
- Show retry options when appropriate
- Log errors for debugging

### Performance

- Cache product configurations
- Cache LOV data for static values
- Lazy load forms per step
- Optimize image/file handling

---

## 8. Clean Architecture Summary

### Architecture Principles

1. **No Either/Result Types**: Error handling is done through exceptions (`AppException`) instead of functional programming patterns.

2. **Layer Separation**:
   - **Domain Layer (Entities)**: Pure business objects with no dependencies
   - **Data Layer (Models & DTOs)**: 
     - Models extend Entities and handle JSON serialization
     - DTOs are used by the Presentation layer
   - **Presentation Layer**: BLoC, Screens, Widgets consume DTOs only

3. **Data Flow**:
   ```
   API → Datasource (JSON → Model) → Repository (Model/Entity) → 
   BLoC (Entity → DTO) → UI (DTO)
   ```

4. **DTO Usage in Presentation**:
   - BLoC states contain DTOs
   - Widgets receive DTOs from BLoC states
   - All presentation layer code works with DTOs, not Entities or Models

5. **Entity to DTO Conversion**:
   - Done in BLoC layer
   - DTOs have `fromEntity()` factory constructors
   - DTOs have `toEntity()` methods if needed

### Example: Complete Flow

```dart
// 1. Datasource (Data Layer)
class ProductRemoteDatasourceImpl {
  Future<ProductModel> getProductConfiguration(String productId) async {
    final response = await _dio.get('/api/v1/products/$productId/configuration');
    return ProductModel.fromJson(response.data);  // JSON → Model
  }
}

// 2. Repository (Data Layer)
class ProductRepositoryImpl {
  final ProductRemoteDatasource _datasource;
  
  Future<ProductEntity> getProductConfiguration(String productId) async {
    final model = await _datasource.getProductConfiguration(productId);
    return model;  // Model extends Entity, so can return as Entity
  }
}

// 3. BLoC (Presentation Layer)
class ProductBloc {
  final ProductRepository _repository;
  
  Future<void> _onLoadProduct(LoadProduct event, Emitter<ProductState> emit) async {
    final entity = await _repository.getProductConfiguration(event.productId);
    final dto = ProductDto.fromEntity(entity);  // Entity → DTO
    emit(ProductLoaded(dto));  // State contains DTO
  }
}

// 4. Screen/Widget (Presentation Layer)
class ProductSelectionScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoaded) {
          final productDto = state.product;  // DTO from state
          return ProductCard(product: productDto);  // Widget uses DTO
        }
        return LoadingWidget();
      },
    );
  }
}
```

### Benefits of This Approach

1. **Clear Separation**: Domain logic is independent of data sources and UI
2. **Testability**: Each layer can be tested independently
3. **Maintainability**: Changes in one layer don't affect others
4. **Scalability**: Easy to add new data sources or change UI frameworks
5. **Type Safety**: DTOs provide clear contracts for presentation layer
6. **No Functional Dependencies**: Simple exception-based error handling

---

## 9. Guide: Adding New Features with BLoC Pattern

This guide explains how to add new features following the clean architecture and BLoC pattern with DTOs.

### Folder Structure

```
lib/
├── domain/
│   └── usecase/
│       └── feature_name/          # Feature-specific usecases
│           └── get_feature_usecase.dart
├── presentation/
│   └── features/
│       └── feature_name/          # Feature folder
│           ├── bloc/
│           │   └── FeatureBlocName/  # Named bloc folder (multiple blocs possible per screen)
│           │       ├── feature_bloc_name_event.dart
│           │       ├── feature_bloc_name_state.dart
│           │       └── feature_bloc_name_bloc.dart
│           └── screens/
│               └── feature_screen.dart
├── core/
│   ├── bloc_service_locator.dart  # Dependency Injection
│   └── enum/
│       └── state_enum.dart        # StateEnum for pageable states
```

### Step 1: Check the UseCase Return Type and Parameters

**Always check the usecase first** - this guides your BLoC implementation.

```dart
// Example UseCase
class GetFeatureUsecase {
  final FeatureRepository _repository;
  
  GetFeatureUsecase(this._repository);
  
  // Check return type: Entity, List<Entity>, or PageData<Entity>
  Future<FeatureEntity> call(String id) async {
    return await _repository.getFeature(id);
  }
  
  // OR if pageable:
  Future<PageData<FeatureEntity>> call({
    int page = 1,
    int size = 10,
    String? search,
  }) async {
    return await _repository.getFeatures(page: page, size: size, search: search);
  }
}
```

**Key Points:**
- If return type is `PageData<T>`, create pageable states with `StateEnum`
- If return type is `Entity` or `List<Entity>`, create non-pageable states
- Parameters guide what events you need (e.g., search params → search event)

### Step 2: Create BLoC Events

**Pattern: Abstract base class extending Equatable**

```dart
import 'package:equatable/equatable.dart';

abstract class FeatureEvent extends Equatable {
  const FeatureEvent();

  @override
  List<Object?> get props => [];
}

// For one-time fetch (non-pageable)
class FetchFeatureEvent extends FeatureEvent {
  const FetchFeatureEvent({this.id});
  
  final String? id;
  
  @override
  List<Object?> get props => [id];
}

// For pageable data (with PageData<T> return)
class FetchFeatureEvent extends FeatureEvent {
  const FetchFeatureEvent({
    this.page = 1,
    this.size = 10,
    this.search,
  });
  
  final int page;
  final int size;
  final String? search;
  
  @override
  List<Object?> get props => [page, size, search];
}

class NextPageFeatureEvent extends FeatureEvent {
  const NextPageFeatureEvent({
    this.page = 1,
    this.size = 10,
    this.search,
  });
  
  final int page;
  final int size;
  final String? search;
  
  @override
  List<Object?> get props => [page, size, search];
}

// Reset for pageable (when search changes or refresh needed)
class ResetFeatureEvent extends FeatureEvent {}

// For submitting/saving payload
class SubmitFeatureEvent extends FeatureEvent {
  const SubmitFeatureEvent({required this.payload});
  
  final Map<String, dynamic> payload;
  
  @override
  List<Object?> get props => [payload];
}

class SaveFeatureEvent extends FeatureEvent {
  const SaveFeatureEvent({required this.payload});
  
  final Map<String, dynamic> payload;
  
  @override
  List<Object?> get props => [payload];
}
```

### Step 3: Create BLoC States

**Pattern depends on pageable or non-pageable:**

#### For Pageable (when usecase returns `PageData<T>`)

```dart
import 'package:equatable/equatable.dart';
import 'package:core/enum/state_enum.dart';  // StateEnum.initial, loading, success, error, loadingMore
import 'package:domain/entities/page_data.dart';  // PageData<T>

abstract class FeatureState extends Equatable {
  const FeatureState();

  @override
  List<Object?> get props => [];
}

class InitialFeatureState extends FeatureState {}

class LoadingFeatureState extends FeatureState {}

class ErrorFeatureState extends FeatureState {
  const ErrorFeatureState({required this.message});
  
  final String message;
  
  @override
  List<Object?> get props => [message];
}

// Pageable success state with StateEnum
class SuccessFeatureState extends FeatureState {
  const SuccessFeatureState({
    required this.data,
    this.status = StateEnum.initial,
  });
  
  // PageData contains the list and pagination info
  final PageData<FeatureDto> data;  // Use DTO, not Entity!
  final StateEnum status;
  
  @override
  List<Object?> get props => [data, status];
  
  // Always add copyWith for pageable states
  SuccessFeatureState copyWith({
    PageData<FeatureDto>? data,
    StateEnum? status,
  }) {
    return SuccessFeatureState(
      data: data ?? this.data,
      status: status ?? this.status,
    );
  }
}
```

#### For Non-Pageable (when usecase returns `Entity` or `List<Entity>`)

```dart
import 'package:equatable/equatable.dart';

abstract class FeatureState extends Equatable {
  const FeatureState();

  @override
  List<Object?> get props => [];
}

class InitialFeatureState extends FeatureState {}

class LoadingFeatureState extends FeatureState {}

class ErrorFeatureState extends FeatureState {
  const ErrorFeatureState({required this.message});
  
  final String message;
  
  @override
  List<Object?> get props => [message];
}

// Non-pageable success state (no StateEnum needed)
class SuccessFeatureState extends FeatureState {
  const SuccessFeatureState({required this.data});
  
  // Use DTO, not Entity!
  final FeatureDto data;  // Or List<FeatureDto> if list
  
  @override
  List<Object?> get props => [data];
  
  // Add copyWith if needed
  SuccessFeatureState copyWith({
    FeatureDto? data,
  }) {
    return SuccessFeatureState(
      data: data ?? this.data,
    );
  }
}
```

**Key Rules:**
- Always use **DTOs** in states, not Entities
- For pageable: Use `StateEnum` and `PageData<Dto>`
- For non-pageable: Use direct `Dto` or `List<Dto>`
- Always add `copyWith` for success states (especially pageable)
- Avoid nullable data when possible (use empty object/array instead)

### Step 4: Create BLoC Implementation

**Example: Pageable BLoC**

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domain/usecase/feature/get_feature_usecase.dart';
import 'package:domain/entities/page_data.dart';
import 'package:data/dto/feature_dto.dart';
import 'package:core/enum/state_enum.dart';
import 'feature_bloc_name_event.dart';
import 'feature_bloc_name_state.dart';

class FeatureBlocName extends Bloc<FeatureEvent, FeatureState> {
  final GetFeatureUsecase _getFeatureUsecase;

  FeatureBlocName(this._getFeatureUsecase) : super(InitialFeatureState()) {
    on<FetchFeatureEvent>(_onFetchFeature);
    on<NextPageFeatureEvent>(_onNextPageFeature);
    on<ResetFeatureEvent>(_onResetFeature);
    on<SubmitFeatureEvent>(_onSubmitFeature);
  }

  Future<void> _onFetchFeature(
    FetchFeatureEvent event,
    Emitter<FeatureState> emit,
  ) async {
    emit(LoadingFeatureState());

    try {
      // UseCase returns PageData<FeatureEntity>
      final pageDataEntity = await _getFeatureUsecase.call(
        page: event.page,
        size: event.size,
        search: event.search,
      );

      // Convert Entity to DTO
      final pageDataDto = PageData<FeatureDto>(
        items: pageDataEntity.items
            .map((entity) => FeatureDto.fromEntity(entity))
            .toList(),
        currentPage: pageDataEntity.currentPage,
        totalPages: pageDataEntity.totalPages,
        totalItems: pageDataEntity.totalItems,
        hasNext: pageDataEntity.hasNext,
        hasPrevious: pageDataEntity.hasPrevious,
      );

      emit(SuccessFeatureState(
        data: pageDataDto,
        status: StateEnum.success,
      ));
    } on AppException catch (e) {
      emit(ErrorFeatureState(message: e.message));
    } catch (e) {
      emit(ErrorFeatureState(message: 'An unexpected error occurred'));
    }
  }

  Future<void> _onNextPageFeature(
    NextPageFeatureEvent event,
    Emitter<FeatureState> emit,
  ) async {
    final currentState = state;
    
    if (currentState is! SuccessFeatureState) return;
    if (!currentState.data.hasNext) return;
    if (currentState.status == StateEnum.loadingMore) return;

    // Update status to loadingMore
    emit(currentState.copyWith(status: StateEnum.loadingMore));

    try {
      final pageDataEntity = await _getFeatureUsecase.call(
        page: event.page,
        size: event.size,
        search: event.search,
      );

      // Convert new items to DTOs
      final newItemsDto = pageDataEntity.items
          .map((entity) => FeatureDto.fromEntity(entity))
          .toList();

      // Append to existing data
      final updatedPageData = PageData<FeatureDto>(
        items: [...currentState.data.items, ...newItemsDto],
        currentPage: pageDataEntity.currentPage,
        totalPages: pageDataEntity.totalPages,
        totalItems: pageDataEntity.totalItems,
        hasNext: pageDataEntity.hasNext,
        hasPrevious: pageDataEntity.hasPrevious,
      );

      emit(currentState.copyWith(
        data: updatedPageData,
        status: StateEnum.success,
      ));
    } on AppException catch (e) {
      emit(currentState.copyWith(status: StateEnum.error));
      emit(ErrorFeatureState(message: e.message));
    } catch (e) {
      emit(currentState.copyWith(status: StateEnum.error));
      emit(ErrorFeatureState(message: 'An unexpected error occurred'));
    }
  }

  Future<void> _onResetFeature(
    ResetFeatureEvent event,
    Emitter<FeatureState> emit,
  ) async {
    emit(InitialFeatureState());
  }

  Future<void> _onSubmitFeature(
    SubmitFeatureEvent event,
    Emitter<FeatureState> emit,
  ) async {
    // Implementation for submit/save
    // Convert DTO to Entity if needed for usecase
    // Handle success/error states
  }
}
```

**Example: Non-Pageable BLoC**

```dart
class FeatureBlocName extends Bloc<FeatureEvent, FeatureState> {
  final GetFeatureUsecase _getFeatureUsecase;

  FeatureBlocName(this._getFeatureUsecase) : super(InitialFeatureState()) {
    on<FetchFeatureEvent>(_onFetchFeature);
  }

  Future<void> _onFetchFeature(
    FetchFeatureEvent event,
    Emitter<FeatureState> emit,
  ) async {
    emit(LoadingFeatureState());

    try {
      // UseCase returns FeatureEntity
      final entity = await _getFeatureUsecase.call(event.id ?? '');

      // Convert Entity to DTO
      final dto = FeatureDto.fromEntity(entity);

      emit(SuccessFeatureState(data: dto));
    } on AppException catch (e) {
      emit(ErrorFeatureState(message: e.message));
    } catch (e) {
      emit(ErrorFeatureState(message: 'An unexpected error occurred'));
    }
  }
}
```

### Step 5: Create Screen UI

**Location:** `presentation/features/feature_name/screens/feature_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:presentation/features/feature_name/bloc/FeatureBlocName/feature_bloc_name_bloc.dart';
import 'package:presentation/features/feature_name/bloc/FeatureBlocName/feature_bloc_name_event.dart';
import 'package:presentation/features/feature_name/bloc/FeatureBlocName/feature_bloc_name_state.dart';

class FeatureScreen extends StatelessWidget {
  const FeatureScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<FeatureBlocName>()
        ..add(FetchFeatureEvent()),
      child: Scaffold(
        appBar: AppBar(title: Text('Feature')),
        body: BlocBuilder<FeatureBlocName, FeatureState>(
          builder: (context, state) {
            if (state is LoadingFeatureState) {
              return Center(child: CircularProgressIndicator());
            }
            
            if (state is ErrorFeatureState) {
              return Center(child: Text(state.message));
            }
            
            if (state is SuccessFeatureState) {
              // Use DTOs from state
              final data = state.data;
              
              // For pageable:
              if (data is PageData<FeatureDto>) {
                return _buildPageableList(context, state);
              }
              
              // For non-pageable:
              return _buildFeatureView(context, data);
            }
            
            return SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildPageableList(BuildContext context, SuccessFeatureState state) {
    final pageData = state.data as PageData<FeatureDto>;
    
    return ListView.builder(
      itemCount: pageData.items.length + (pageData.hasNext ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == pageData.items.length) {
          // Load next page
          context.read<FeatureBlocName>().add(
            NextPageFeatureEvent(
              page: pageData.currentPage + 1,
              size: 10,
            ),
          );
          
          return Center(child: CircularProgressIndicator());
        }
        
        final itemDto = pageData.items[index];
        return ListTile(
          title: Text(itemDto.name),
          // Use DTO properties
        );
      },
    );
  }

  Widget _buildFeatureView(BuildContext context, FeatureDto data) {
    return Center(
      child: Text(data.name), // Use DTO properties
    );
  }
}
```

### Step 6: Add to Dependency Injection

**Location:** `core/bloc_service_locator.dart`

```dart
void initBloc(GetIt sl) {
  // Other bloc registrations above...
  
  // Always add new blocs at the bottom of this function
  
  // With UseCase:
  sl.registerLazySingleton<FeatureBlocName>(
    () => FeatureBlocName(sl<GetFeatureUsecase>()),
  );
  
  // Without UseCase (if bloc doesn't need usecase):
  sl.registerLazySingleton<FeatureBlocName>(
    FeatureBlocName.new,
  );
}
```

### Summary Checklist

- [ ] Check UseCase return type (`PageData<T>` or `Entity`/`List<Entity>`)
- [ ] Create events (pageable: Fetch + NextPage + Reset, non-pageable: Fetch only)
- [ ] Create states with DTOs (pageable: use `StateEnum`, non-pageable: no enum)
- [ ] Implement BLoC (convert Entity → DTO in emit)
- [ ] Create screen UI (consume DTOs from state)
- [ ] Register bloc in `bloc_service_locator.dart`

### Important Reminders

1. **Always use DTOs in states**, never Entities or Models
2. **Convert Entity → DTO in BLoC** before emitting states
3. **For pageable**: Use `StateEnum` and `PageData<Dto>`
4. **For non-pageable**: Use direct `Dto` or `List<Dto>`
5. **Add copyWith** to success states
6. **Register bloc** in DI service locator
7. **Screen location**: `presentation/features/feature_name/screens/`
8. **Bloc location**: `presentation/features/feature_name/bloc/FeatureBlocName/`

