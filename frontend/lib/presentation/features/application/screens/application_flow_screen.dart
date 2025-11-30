import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../../../core/bloc_service_locator.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../data/repositories/form_repository.dart';
import '../../../../data/datasources/remote/application_remote_datasource.dart';
import '../../../../data/dto/product_dto.dart';
import '../../../../data/dto/form_dto.dart';
import '../../../widgets/dynamic_form/dynamic_form_widget.dart';

/// Application Flow Screen - Main screen for product application
class ApplicationFlowScreen extends StatefulWidget {
  final String productId;
  final String? applicationSource;
  final Map<String, dynamic>? sourceMetadata;

  const ApplicationFlowScreen({
    super.key,
    required this.productId,
    this.applicationSource,
    this.sourceMetadata,
  });

  @override
  State<ApplicationFlowScreen> createState() => _ApplicationFlowScreenState();
}

class _ApplicationFlowScreenState extends State<ApplicationFlowScreen> {
  ProductDto? _productConfig;
  bool _isLoading = true;
  String? _error;
  int _currentStepIndex = 0;
  final Map<String, FormDto> _formCache = {};
  final Map<String, Map<String, dynamic>> _formValues = {};
  final Map<String, GlobalKey<DynamicFormWidgetState>> _formKeys = {};
  final Map<String, bool> _formValidStates = {};
  final Map<String, String> _formErrors = {}; // Track form loading errors
  bool _isSubmitting = false;
  late final ApplicationRemoteDatasource _applicationDatasource;

  @override
  void initState() {
    super.initState();
    _applicationDatasource = ApplicationRemoteDatasourceImpl(
      getIt<Dio>(),
    );
    _loadProductConfiguration();
  }

  Future<void> _loadProductConfiguration() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repository = getIt<ProductRepository>();
      final entity = await repository.getProductConfiguration(
        productId: widget.productId,
        applicationSource: widget.applicationSource,
        sourceMetadata: widget.sourceMetadata,
      );

      final productConfig = ProductDto.fromEntity(entity);

      setState(() {
        _productConfig = productConfig;
        _isLoading = false;
      });

      // Pre-load all forms for better UX
      _preloadForms(productConfig.steps);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_productConfig?.productName ?? 'Application'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/products'),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error: $_error',
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadProductConfiguration,
                        child: const Text('Retry'),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => context.go('/products'),
                        child: const Text('Back to Products'),
                      ),
                    ],
                  ),
                )
              : _productConfig == null
                  ? const Center(child: Text('Product configuration not found'))
                  : _buildApplicationContent(),
    );
  }

  Widget _buildApplicationContent() {
    // Filter out steps without forms (like product_selection which is redundant)
    final steps = _productConfig!.steps.where((step) {
      // Skip product_selection step since product is already selected
      return step.stepId != 'product_selection';
    }).toList();
    
    // Adjust current step index if we filtered steps
    final originalSteps = _productConfig!.steps;
    final filteredCurrentIndex = originalSteps
        .indexWhere((s) => s.stepId == (steps.isNotEmpty && _currentStepIndex < originalSteps.length 
            ? originalSteps[_currentStepIndex].stepId 
            : null));
    
    final currentIndex = filteredCurrentIndex >= 0 && filteredCurrentIndex < steps.length
        ? filteredCurrentIndex
        : (_currentStepIndex < steps.length ? _currentStepIndex : 0);
    
    if (steps.isEmpty) {
      return const Center(child: Text('No steps configured for this product'));
    }

    return Column(
      children: [
        // Step Progress Indicator
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Step ${currentIndex + 1} of ${steps.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (currentIndex + 1) / steps.length,
                backgroundColor: Colors.grey[300],
              ),
              const SizedBox(height: 8),
              Text(
                steps[currentIndex].stepName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),

        // Steps List (Collapsible)
        ExpansionTile(
          title: const Text('View All Steps'),
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: steps.length,
              itemBuilder: (context, index) {
                final step = steps[index];
                final isCurrent = index == currentIndex;
                final isCompleted = index < currentIndex;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isCurrent
                        ? Theme.of(context).colorScheme.primary
                        : isCompleted
                            ? Colors.green
                            : Colors.grey,
                    child: isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                  ),
                  title: Text(
                    step.stepName,
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCurrent
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                  trailing: isCurrent
                      ? const Icon(Icons.arrow_forward_ios, size: 16)
                      : null,
                );
              },
            ),
          ],
        ),

        const Divider(),

        // Current Step Content
        Expanded(
          child: _buildStepContent(steps[currentIndex]),
        ),

        // Navigation Buttons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
              boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton.icon(
                onPressed: currentIndex > 0
                    ? () {
                        setState(() {
                          // Find the previous step in original list
                          final prevStep = steps[currentIndex - 1];
                          _currentStepIndex = originalSteps.indexWhere((s) => s.stepId == prevStep.stepId);
                        });
                      }
                    : null,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Previous'),
              ),
              ElevatedButton.icon(
                onPressed: currentIndex < steps.length - 1
                    ? () => _handleNextStep(steps, currentIndex, originalSteps)
                    : _isSubmitting
                        ? null
                        : () => _submitApplication(),
                icon: Icon(
                  currentIndex < steps.length - 1
                      ? Icons.arrow_forward
                      : Icons.check,
                ),
                label: Text(
                  _isSubmitting
                      ? 'Submitting...'
                      : (currentIndex < steps.length - 1
                          ? 'Next'
                          : 'Submit'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent(StepDto step) {
    // Check if step should have a form
    // Skip steps that don't need forms
    final skipFormSteps = ['product_selection', 'review', 'status'];
    if (skipFormSteps.contains(step.stepId)) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              step.stepName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Step ID: ${step.stepId}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Order: ${step.order}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      step.stepId == 'product_selection'
                          ? 'Product has already been selected.'
                          : step.stepId == 'review'
                              ? 'Please review your information before submitting.'
                              : step.stepId == 'status'
                                  ? 'Application status will be displayed here.'
                                  : 'This step does not have a form configuration.',
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Load form if not cached
    // Try to get form by step_id first, then fall back to form_id
    final form = _formCache[step.stepId] ?? (step.formId != null ? _formCache[step.formId!] : null);
    
    if (form == null) {
      // Check if there was an error loading this form
      if (_formErrors.containsKey(step.stepId)) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Failed to load form',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  _formErrors[step.stepId]!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _formErrors.remove(step.stepId);
                    });
                    _loadForm(step.stepId, step.formId);
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      }
      
      // Load form using step_id (preferred method - auto-generates forms)
      // Falls back to form_id if step_id method fails
      _loadForm(step.stepId, step.formId);
      
      // Show loading state
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Loading form for ${step.stepName}...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    // Get form values for this step
    final initialValues = _formValues[step.stepId] ?? {};
    
    // Get or create form key
    if (!_formKeys.containsKey(step.stepId)) {
      _formKeys[step.stepId] = GlobalKey<DynamicFormWidgetState>();
    }
    final formKey = _formKeys[step.stepId]!;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            form.formTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: DynamicFormWidget(
              key: formKey,
              form: form,
              initialValues: initialValues,
              onChanged: (values) {
                setState(() {
                  _formValues[step.stepId] = values;
                });
              },
              onValidated: (values, errors) {
                setState(() {
                  _formValidStates[step.stepId] = errors.isEmpty;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _preloadForms(List<StepDto> steps) async {
    final formRepository = getIt<FormRepository>();
    
    // Preload forms for all steps that might need them
    // Use step_id as primary method, fall back to form_id if available
    for (final step in steps) {
      // Skip steps that don't need forms
      if (step.stepId == 'product_selection' || 
          step.stepId == 'review' || 
          step.stepId == 'status') {
        continue;
      }

      // Create cache key from step_id (forms are keyed by step_id for easy lookup)
      if (!_formCache.containsKey(step.stepId)) {
        try {
          // Try to get form by step_id first (recommended method)
          final entity = await formRepository.getFormByStep(step.stepId);
          final formDto = FormDto.fromEntity(entity);
          setState(() {
            _formCache[step.stepId] = formDto;
            // Also cache by form_id if available
            if (formDto.formId.isNotEmpty) {
              _formCache[formDto.formId] = formDto;
            }
          });
        } catch (e) {
          // If step doesn't have a form, that's okay - just log it
          debugPrint('Step ${step.stepId} does not have a form: $e');
          // Try using form_id if available
          if (step.formId != null && step.formId!.isNotEmpty) {
            try {
              final entity = await formRepository.getFormConfiguration(step.formId!);
              final formDto = FormDto.fromEntity(entity);
              setState(() {
                _formCache[step.stepId] = formDto;
                _formCache[step.formId!] = formDto;
              });
            } catch (formError) {
              debugPrint('Failed to load form ${step.formId} for step ${step.stepId}: $formError');
            }
          }
        }
      }
    }
  }

  Future<void> _loadForm(String stepId, String? formId) async {
    // Check if already cached by step_id
    if (_formCache.containsKey(stepId)) {
      return; // Already loaded
    }

    // Also check by form_id if provided
    if (formId != null && formId.isNotEmpty && _formCache.containsKey(formId)) {
      // Copy to step_id cache for consistency
      setState(() {
        _formCache[stepId] = _formCache[formId]!;
      });
      return;
    }

    try {
      final repository = getIt<FormRepository>();
      dynamic entity;
      
      // Try step_id first (recommended method - auto-generates forms)
      try {
        entity = await repository.getFormByStep(stepId);
      } catch (stepError) {
        // If step_id fails and form_id is available, try form_id
        if (formId != null && formId.isNotEmpty) {
          entity = await repository.getFormConfiguration(formId);
        } else {
          rethrow; // Re-throw step_id error if no form_id available
        }
      }
      
      final formDto = FormDto.fromEntity(entity);
      setState(() {
        _formCache[stepId] = formDto;
        // Also cache by form_id
        if (formDto.formId.isNotEmpty) {
          _formCache[formDto.formId] = formDto;
        }
        // Cache by provided form_id if different
        if (formId != null && formId.isNotEmpty && formId != formDto.formId) {
          _formCache[formId] = formDto;
        }
        // Clear any previous errors for this form
        _formErrors.remove(stepId);
      });
    } catch (e) {
      // Store error for this specific form
      debugPrint('Failed to load form for step $stepId: $e');
      setState(() {
        _formErrors[stepId] = e.toString();
      });
    }
  }

  void _handleNextStep(List<StepDto> steps, int currentIndex, List<StepDto> originalSteps) {
    // Validate current form before proceeding
    final currentStep = steps[currentIndex];
    
    // Check if this step has a form (skip steps that don't need forms)
    final skipFormSteps = ['product_selection', 'review', 'status'];
    final hasForm = !skipFormSteps.contains(currentStep.stepId) && 
                    (_formCache.containsKey(currentStep.stepId) || 
                     (currentStep.formId != null && _formCache.containsKey(currentStep.formId)));
    
    if (hasForm) {
      final formKey = _formKeys[currentStep.stepId];
      if (formKey?.currentState != null) {
        // Get form values first to ensure they're saved
        final formValues = formKey!.currentState!.getFormValues();
        setState(() {
          _formValues[currentStep.stepId] = formValues;
        });
        
        // Validate form
        final isValid = formKey.currentState!.validate();
        if (!isValid) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please fix form errors before proceeding'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      } else {
        // Form key doesn't exist yet, might still be loading
        // Wait a bit and check again
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            _handleNextStep(steps, currentIndex, originalSteps);
          }
        });
        return;
      }
    }
    
    // Move to next step
    setState(() {
      if (currentIndex < steps.length - 1) {
        final nextStep = steps[currentIndex + 1];
        _currentStepIndex = originalSteps.indexWhere((s) => s.stepId == nextStep.stepId);
        if (_currentStepIndex < 0) {
          _currentStepIndex = originalSteps.length; // Should not happen
        }
      }
    });
  }

  Future<void> _submitApplication() async {
    // Validate current form before submission
    final steps = _productConfig!.steps;
    final currentStep = steps[_currentStepIndex];
    if (currentStep.formId != null && currentStep.formId!.isNotEmpty) {
      final formKey = _formKeys[currentStep.stepId];
      if (formKey?.currentState != null) {
        // Save current form values
        final formValues = formKey!.currentState!.getFormValues();
        setState(() {
          _formValues[currentStep.stepId] = formValues;
        });
        
        // Validate current form
        final isValid = formKey.currentState!.validate();
        if (!isValid) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please fix form errors before submitting'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }
    }

    // Validate all forms
    final validationErrors = <String>[];
    for (final step in steps) {
      if (step.formId != null && step.formId!.isNotEmpty) {
        final formKey = _formKeys[step.stepId];
        if (formKey?.currentState != null) {
          // Ensure we have the latest form values
          final formValues = formKey!.currentState!.getFormValues();
          setState(() {
            _formValues[step.stepId] = formValues;
          });
          
          if (!formKey.currentState!.validate()) {
            validationErrors.add(step.stepName);
          }
        }
      }
    }

    if (validationErrors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fix errors in: ${validationErrors.join(", ")}',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Application'),
        content: Text(
          'Are you sure you want to submit your application for ${_productConfig?.productName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    // Submit application
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Prepare step data - convert form values to step_data format
      final stepData = <String, dynamic>{};
      for (final step in steps) {
        if (_formValues.containsKey(step.stepId)) {
          stepData[step.stepId] = _formValues[step.stepId];
        }
      }

      final result = await _applicationDatasource.submitApplication(
        widget.productId,
        stepData,
        widget.applicationSource ?? 'DIGITAL',
        widget.sourceMetadata,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Application submitted successfully! ID: ${result['application_id']}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );

        // Navigate back to products after a delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            context.go('/products');
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit application: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}

