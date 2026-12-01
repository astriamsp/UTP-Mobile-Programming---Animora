
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<Map<String, dynamic>> schedules = [];
  List<Map<String, dynamic>> pets = [];

  final titleController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  int? selectedPetId;

  static const Color sage = Color(0xFF879B83);
  static const Color dark = Color(0xFF384638);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final petData = await DatabaseHelper.instance.getPets();
    final scheduleData = await DatabaseHelper.instance.getSchedules();

    if (!mounted) return;

    setState(() {
      pets = petData;
      schedules = scheduleData;
    });
  }

  Future<void> showScheduleForm({
    Map<String, dynamic>? schedule,
  }) async {
    if (pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a pet first!'),
        ),
      );
      return;
    }

    final isEditing = schedule != null;

    final initialDate = isEditing
        ? DateTime.parse(schedule!['date_time'])
        : DateTime.now();

    titleController.text = isEditing ? schedule!['title'] : '';

    selectedPetId = isEditing
        ? schedule!['pet_id'] as int
        : pets.first['id'] as int;

    selectedDate = initialDate;

    selectedTime = TimeOfDay(
      hour: initialDate.hour,
      minute: initialDate.minute,
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Schedule' : 'Add New Schedule',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Care Activity',
                        hintText: 'Example: Bath Time',
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<int>(
                      initialValue: selectedPetId,
                      decoration: const InputDecoration(
                        labelText: 'Select Pet',
                      ),
                      items: pets.map((pet) {
                        return DropdownMenuItem<int>(
                          value: pet['id'] as int,
                          child: Text(pet['name']),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedPetId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 15),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Date'),
                      subtitle: Text(
                        '${selectedDate.day}/'
                        '${selectedDate.month}/'
                        '${selectedDate.year}',
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (date != null) {
                          setDialogState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time),
                      title: const Text('Time'),
                      subtitle: Text(selectedTime.format(context)),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );

                        if (time != null) {
                          setDialogState(() {
                            selectedTime = time;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty ||
                        selectedPetId == null) {
                      return;
                    }

                    final dateTime = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );

                    final data = {
                      'pet_id': selectedPetId,
                      'title': titleController.text.trim(),
                      'date_time': dateTime.toIso8601String(),
                    };

                    if (isEditing) {
                      await DatabaseHelper.instance.updateSchedule(
                        schedule!['id'] as int,
                        data,
                      );
                    } else {
                      await DatabaseHelper.instance.insertSchedule(data);
                    }

                    if (!dialogContext.mounted) return;

                    Navigator.pop(dialogContext);
                    await loadData();
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> removeSchedule(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Schedule?'),
          content: const Text(
            'Are you sure you want to delete this schedule?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await DatabaseHelper.instance.deleteSchedule(id);
      await loadData();
    }
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),
              const Text(
                'Care Schedule 📅',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Never miss an important care routine.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => showScheduleForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add New Schedule'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: sage,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: schedules.isEmpty
                    ? const Center(
                        child: Text(
                          'No schedules yet.\n'
                          'Create your first care schedule!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadData,
                        child: ListView.builder(
                          itemCount: schedules.length,
                          itemBuilder: (context, index) {
                            final schedule = schedules[index];

                            final date = DateTime.parse(
                              schedule['date_time'],
                            );

                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: sage.withValues(
                                    alpha: 0.15,
                                  ),
                                  child: const Icon(
                                    Icons.event_note,
                                    color: sage,
                                  ),
                                ),
                                title: Text(
                                  schedule['title'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: dark,
                                  ),
                                ),
                                subtitle: Text(
                                  '${schedule['pet_name']}\n'
                                  '${formatDate(date)} • '
                                  '${formatTime(date)}',
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      showScheduleForm(
                                        schedule: schedule,
                                      );
                                    } else if (value == 'delete') {
                                      removeSchedule(
                                        schedule['id'] as int,
                                      );
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
