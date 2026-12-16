import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/utils/dialog_utils.dart';
import 'package:evently_c21_online/core/utils/validators.dart';
import 'package:evently_c21_online/data/firebase/events_firestore_service.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:evently_c21_online/ui/widgets/categories_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class EventManagementScreen extends StatefulWidget {
  const EventManagementScreen({super.key});

  @override
  State<EventManagementScreen> createState() => _EventManagementScreenState();
}

class _EventManagementScreenState extends State<EventManagementScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  CategoryModel _selectedCategory = CategoryModel.categories.first;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _showDateError = false;
  bool _showTimeError = false;

  // if an event is sent as an argument the screen works in edit mode
  Event? _editingEvent;
  bool _isInitialized = false;

  bool get _isEditMode => _editingEvent != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInitialized) return;
    _isInitialized = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Event) {
      _editingEvent = args;
      _titleController.text = args.title ?? '';
      _descriptionController.text = args.description ?? '';
      _selectedCategory = CategoryModel.getById(args.category);
      _selectedDate = args.date;
      _selectedTime = args.timeOfDay;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: _selectedDate != null && _selectedDate!.isBefore(now)
          ? _selectedDate!
          : now,
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
        _showDateError = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
        _showTimeError = false;
      });
    }
  }

  Future<void> _onAddEventPressed() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasDate = _selectedDate != null;
    final hasTime = _selectedTime != null;

    setState(() {
      _showDateError = !hasDate;
      _showTimeError = !hasTime;
    });

    if (!isFormValid || !hasDate || !hasTime) {
      return;
    }

    DialogUtils.showLoadingDialog(
      context,
      message: context.localizations.loading,
    );

    try {
      final event = Event(
        id: _editingEvent?.id,
        uid: _editingEvent?.uid,
        creatorId: _editingEvent?.creatorId,
        likes: _editingEvent?.likes,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        timeOfDay: _selectedTime,
        category: _selectedCategory.id,
      );

      if (_isEditMode) {
        await EventsFirestoreService.updateEvent(event);
      } else {
        await EventsFirestoreService.addEvent(event);
      }

      if (!mounted) return;
      DialogUtils.hideDialog(context);

      await DialogUtils.showActionDialog(
        context,
        title: context.localizations.success,
        message: _isEditMode
            ? context.localizations.eventUpdatedSuccessfully
            : context.localizations.eventAddedSuccessfully,
        postActionTitle: context.localizations.ok,
        postAction: () async {
          if (mounted) {
            Navigator.pop(context);
          }
        },
      );
    } catch (e) {
      if (!mounted) return;
      DialogUtils.hideDialog(context);

      await DialogUtils.showActionDialog(
        context,
        title: context.localizations.error,
        message: e.toString(),
        postActionTitle: context.localizations.ok,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppConfigProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: context.colors.outline),
              ),
              child: Icon(
                Icons.chevron_left,
                color: context.colors.primary,
              ),
            ),
          ),
        ),
        title: Text(
          _isEditMode
              ? context.localizations.editEvent
              : context.localizations.addEvent,
          style: context.titleSmall?.copyWith(
            color: context.colors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.colors.outline),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  _selectedCategory.getImage(provider.isDark),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _selectedCategory.icon,
                          size: 48,
                          color: context.colors.primary,
                        ),
                        8.verticalSpacing,
                        Text(
                          _selectedCategory.getLocalizedName(context),
                          style: context.titleMedium?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              16.verticalSpacing,
              CategoriesTabBar(
                categories: CategoryModel.categories,
                selectedCategory: _selectedCategory,
                onCategorySelected: (category) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              ),
              16.verticalSpacing,
              Text(
                context.localizations.title,
                style: context.bodyLarge?.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
              8.verticalSpacing,
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (input) =>
                    Validators.validateEventTitle(input, context),
                decoration: InputDecoration(
                  hintText: context.localizations.eventTitle,
                ),
              ),
              16.verticalSpacing,
              Text(
                context.localizations.description,
                style: context.bodyLarge?.copyWith(
                  color: context.colors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
              8.verticalSpacing,
              TextFormField(
                controller: _descriptionController,
                maxLines: 5,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (input) =>
                    Validators.validateEventDescription(input, context),
                decoration: InputDecoration(
                  hintText: context.localizations.eventDescription,
                ),
              ),
              16.verticalSpacing,
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    color: context.colors.primary,
                  ),
                  8.horizontalSpacing,
                  Text(
                    context.localizations.eventDate,
                    style: context.bodyLarge?.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _pickDate,
                    child: Text(
                      _selectedDate != null
                          ? DateFormat(
                              'dd MMM yyyy',
                              provider.locale,
                            ).format(_selectedDate!)
                          : context.localizations.chooseDate,
                      style: context.bodyLarge?.copyWith(
                        color: context.colors.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: context.colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_showDateError && _selectedDate == null)
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    context.localizations.pleaseChooseDate,
                    style: context.bodySmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: context.colors.primary,
                  ),
                  8.horizontalSpacing,
                  Text(
                    context.localizations.eventTime,
                    style: context.bodyLarge?.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _pickTime,
                    child: Text(
                      _selectedTime != null
                          ? _selectedTime!.format(context)
                          : context.localizations.chooseTime,
                      style: context.bodyLarge?.copyWith(
                        color: context.colors.primary,
                        decoration: TextDecoration.underline,
                        decorationColor: context.colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_showTimeError && _selectedTime == null)
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    context.localizations.pleaseChooseTime,
                    style: context.bodySmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              24.verticalSpacing,
              FilledButton(
                onPressed: _onAddEventPressed,
                child: Text(
                  _isEditMode
                      ? context.localizations.updateEvent
                      : context.localizations.addEvent,
                ),
              ),
              16.verticalSpacing,
            ],
          ),
        ),
      ),
    );
  }
}
