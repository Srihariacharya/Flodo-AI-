import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../providers/draft_provider.dart';
import '../utils/constants.dart';
import '../widgets/loading_overlay.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  bool get isEditing => task != null;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late String _selectedStatus;
  late String _selectedDate;
  int? _selectedBlocker;
  bool _draftRestored = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (widget.isEditing) {
      // Editing mode: populate from existing task
      _titleController = TextEditingController(text: widget.task!.title);
      _descriptionController =
          TextEditingController(text: widget.task!.description);
      _selectedStatus = widget.task!.status;
      _selectedDate = widget.task!.dueDate;
      _selectedBlocker = widget.task!.blockedBy;
    } else {
      // Create mode: check for draft
      final draft = context.read<DraftProvider>();
      if (draft.hasDraft) {
        _titleController = TextEditingController(text: draft.title);
        _descriptionController =
            TextEditingController(text: draft.description);
        _selectedStatus = draft.status;
        _selectedDate =
            draft.dueDate.isNotEmpty ? draft.dueDate : _todayFormatted();
        _selectedBlocker = draft.blockedBy;
        _draftRestored = true;
      } else {
        _titleController = TextEditingController();
        _descriptionController = TextEditingController();
        _selectedStatus = TaskStatus.todo;
        _selectedDate = _todayFormatted();
        _selectedBlocker = null;
      }
    }
  }

  String _todayFormatted() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // Save draft when app goes to background (only for new tasks)
      if (!widget.isEditing) {
        _saveDraft();
      }
    }
  }

  void _saveDraft() {
    final draft = context.read<DraftProvider>();
    draft.updateDraft(
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _selectedDate,
      status: _selectedStatus,
      blockedBy: _selectedBlocker,
    );
    draft.saveDraft();
  }

  Future<void> _selectDate() async {
    final initialDate = DateTime.tryParse(_selectedDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
            dialogBackgroundColor: AppColors.background,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TaskProvider>();

    if (provider.isSaving) return; // Prevent double-tap

    bool success;

    if (widget.isEditing) {
      final data = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'due_date': _selectedDate,
        'status': _selectedStatus,
        'blocked_by': _selectedBlocker,
      };
      success = await provider.updateTask(widget.task!.id!, data);
    } else {
      final task = Task(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dueDate: _selectedDate,
        status: _selectedStatus,
        blockedBy: _selectedBlocker,
      );
      success = await provider.createTask(task);
    }

    if (success && mounted) {
      // Clear draft on successful save
      if (!widget.isEditing) {
        context.read<DraftProvider>().clearDraft();
      }
      Navigator.pop(context);
    } else if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'An error occurred'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        return LoadingOverlay(
          isLoading: provider.isSaving,
          message: AppStrings.saving,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    color: AppColors.textPrimary),
                onPressed: () {
                  // Save draft on back if creating
                  if (!widget.isEditing) {
                    _saveDraft();
                  }
                  Navigator.pop(context);
                },
              ),
              title: Text(
                widget.isEditing
                    ? AppStrings.editTask
                    : AppStrings.createTask,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              actions: [
                if (!widget.isEditing && _draftRestored)
                  TextButton.icon(
                    onPressed: () {
                      context.read<DraftProvider>().clearDraft();
                      setState(() {
                        _titleController.clear();
                        _descriptionController.clear();
                        _selectedStatus = TaskStatus.todo;
                        _selectedDate = _todayFormatted();
                        _selectedBlocker = null;
                        _draftRestored = false;
                      });
                    },
                    icon: const Icon(Icons.clear_all_rounded,
                        color: AppColors.textMuted, size: 18),
                    label: const Text('Clear Draft',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 12)),
                  ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Draft restored banner
                    if (_draftRestored && !widget.isEditing)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.accent.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.restore_rounded,
                                color: AppColors.accent, size: 20),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                AppStrings.draftRestored,
                                style: TextStyle(
                                    color: AppColors.accent, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Title field
                    _buildLabel('Title'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _titleController,
                      hint: 'Enter task title...',
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Title is required' : null,
                    ),

                    const SizedBox(height: 24),

                    // Description field
                    _buildLabel('Description'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _descriptionController,
                      hint: 'Enter task description...',
                      maxLines: 4,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Description is required'
                          : null,
                    ),

                    const SizedBox(height: 24),

                    // Due Date
                    _buildLabel('Due Date'),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: AppColors.primary, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              _selectedDate,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.edit_rounded,
                                color: AppColors.textMuted, size: 16),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Status
                    _buildLabel('Status'),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedStatus,
                          isExpanded: true,
                          dropdownColor: AppColors.surfaceLight,
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 15),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textMuted),
                          items: TaskStatus.all.map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: TaskStatus.getColor(status),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(status),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedStatus = v);
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Blocked By
                    _buildLabel('Blocked By (Optional)'),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int?>(
                          value: _selectedBlocker,
                          isExpanded: true,
                          dropdownColor: AppColors.surfaceLight,
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontSize: 15),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textMuted),
                          hint: const Text('None',
                              style: TextStyle(color: AppColors.textMuted)),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('None',
                                  style:
                                      TextStyle(color: AppColors.textSecondary)),
                            ),
                            ...provider.tasks
                                .where((t) =>
                                    t.id != widget.task?.id) // Exclude self
                                .map((t) => DropdownMenuItem<int?>(
                                      value: t.id,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: TaskStatus.getColor(
                                                  t.status),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              t.title,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedBlocker = v),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: provider.isSaving ? null : _saveTask,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              AppColors.primary.withOpacity(0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                          shadowColor: AppColors.primary.withOpacity(0.4),
                        ),
                        child: provider.isSaving
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.isEditing ? 'Update Task' : 'Create Task',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
