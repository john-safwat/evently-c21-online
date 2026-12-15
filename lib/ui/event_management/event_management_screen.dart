import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/utils/validators.dart';
import 'package:evently_c21_online/data/firebase/events_firestore_service.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:evently_c21_online/ui/widgets/categories_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EventManagementScreen extends StatefulWidget {
  const EventManagementScreen({super.key, this.event, this.onSave});

  final Event? event;
  final Future<void> Function(Event)? onSave;

  @override
  State<EventManagementScreen> createState() => _EventManagementScreenState();
}

class _EventManagementScreenState extends State<EventManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late CategoryModel _selectedCategory;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _submitted = false;
  bool _saving = false;
  bool _past = false;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _titleController = TextEditingController(text: event?.title);
    _descriptionController = TextEditingController(text: event?.description);
    _selectedCategory = CategoryModel.getById(event?.category);
    _selectedDate = event?.date;
    _selectedTime = event?.timeOfDay;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = _selectedDate;
    final initial = selected == null || selected.isBefore(today)
        ? today
        : selected;
    final limit = DateTime(today.year + 5, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: initial.isAfter(limit) ? initial : limit,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _past = false;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
      _past = false;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final original = widget.event;
    final draft = Event(
      id: original?.id,
      uid: original?.uid,
      creatorId: original?.creatorId,
      likes: original?.likes,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      date: _selectedDate,
      timeOfDay: _selectedTime,
      category: _selectedCategory.id,
    );
    final start = draft.startsAt;
    setState(() {
      _submitted = true;
      _past = start != null && !start.isAfter(DateTime.now());
    });
    if (!_formKey.currentState!.validate() || start == null || _past) return;

    setState(() => _saving = true);
    try {
      final save = widget.onSave;
      if (save != null) {
        await save(draft);
      } else if (original == null) {
        await EventsFirestoreService.addEvent(draft);
      } else {
        await EventsFirestoreService.updateEvent(original, draft);
      }
      if (!mounted) return;
      final text = context.localizations;
      _notify(
        original == null
            ? text.eventAddedSuccessfully
            : text.eventUpdatedSuccessfully,
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      final text = context.localizations;
      _notify(switch (error) {
        EventSaveError.notOwner => text.eventOwnerOnly,
        EventSaveError.missing => text.eventUnavailable,
        EventSaveError.changed => text.eventChanged,
        EventSaveError.past => text.eventInPast,
        EventSaveError.signedOut => text.eventSignInRequired,
        _ => text.eventSaveFailed,
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppConfigProvider>();
    final text = context.localizations;
    final editing = widget.event != null;
    final labels = MaterialLocalizations.of(context);
    final labelStyle = context.bodyLarge?.copyWith(
      color: context.colors.onSurface,
      fontWeight: FontWeight.w500,
    );
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            color: context.colors.primary,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(
            editing ? text.editEvent : text.addEvent,
            style: context.titleSmall?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: AbsorbPointer(
                    absorbing: _saving,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 2,
                            child: Image.asset(
                              _selectedCategory.getImage(provider.isDark),
                              fit: BoxFit.cover,
                              semanticLabel: _selectedCategory.getLocalizedName(
                                context,
                              ),
                              errorBuilder: (_, _, _) => Icon(
                                _selectedCategory.icon,
                                size: 48,
                                color: context.colors.primary,
                              ),
                            ),
                          ),
                        ),
                        16.verticalSpacing,
                        CategoriesTabBar(
                          categories: CategoryModel.categories,
                          selectedCategory: _selectedCategory,
                          onCategorySelected: (category) {
                            setState(() => _selectedCategory = category);
                          },
                        ),
                        16.verticalSpacing,
                        Text(text.title, style: labelStyle),
                        8.verticalSpacing,
                        TextFormField(
                          key: const Key('eventTitle'),
                          controller: _titleController,
                          textInputAction: TextInputAction.next,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (input) =>
                              Validators.validateEventTitle(input, context),
                          decoration: InputDecoration(
                            hintText: text.eventTitle,
                          ),
                        ),
                        16.verticalSpacing,
                        Text(text.description, style: labelStyle),
                        8.verticalSpacing,
                        TextFormField(
                          key: const Key('eventDescription'),
                          controller: _descriptionController,
                          minLines: 4,
                          maxLines: 7,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (input) =>
                              Validators.validateEventDescription(
                                input,
                                context,
                              ),
                          decoration: InputDecoration(
                            hintText: text.eventDescription,
                          ),
                        ),
                        16.verticalSpacing,
                        _picker(
                          icon: Icons.calendar_month_outlined,
                          label: text.eventDate,
                          value: _selectedDate == null
                              ? text.chooseDate
                              : labels.formatShortDate(_selectedDate!),
                          onPressed: _pickDate,
                          error: _submitted && _selectedDate == null
                              ? text.pleaseChooseDate
                              : null,
                        ),
                        _picker(
                          icon: Icons.access_time,
                          label: text.eventTime,
                          value:
                              _selectedTime?.format(context) ?? text.chooseTime,
                          onPressed: _pickTime,
                          error: _submitted && _selectedTime == null
                              ? text.pleaseChooseTime
                              : _past
                              ? text.eventInPast
                              : null,
                        ),
                        24.verticalSpacing,
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            key: const Key('saveEvent'),
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? SizedBox.square(
                                    dimension: 23,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      semanticsLabel: text.loading,
                                    ),
                                  )
                                : Text(
                                    editing
                                        ? text.saveEventChanges
                                        : text.addEvent,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _picker({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onPressed,
    String? error,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: context.colors.primary),
            8.horizontalSpacing,
            Expanded(
              child: Text(
                label,
                style: context.bodyLarge?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
            ),
            Flexible(
              child: TextButton(
                onPressed: onPressed,
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: context.bodyLarge?.copyWith(
                    color: context.colors.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: context.colors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (error != null)
          Text(
            error,
            style: context.bodySmall?.copyWith(color: context.colors.error),
          ),
      ],
    );
  }
}
