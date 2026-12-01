
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  List<Map<String, dynamic>> pets = [];
  bool isLoading = true;

  final Color darkGreen = const Color(0xFF405B45);
  final Color backgroundColor = const Color(0xFFF8F7F1);

  @override
  void initState() {
    super.initState();
    loadPets();
  }

  Future<void> loadPets() async {
    final data = await DatabaseHelper.instance.getPets();

    if (!mounted) return;

    setState(() {
      pets = data;
      isLoading = false;
    });
  }

  Future<void> showPetForm({Map<String, dynamic>? pet}) async {
    final nameController = TextEditingController(
      text: pet?['name'] ?? '',
    );
    final typeController = TextEditingController(
      text: pet?['type'] ?? '',
    );
    final breedController = TextEditingController(
      text: pet?['breed'] ?? '',
    );
    final ageController = TextEditingController(
      text: pet?['age'] ?? '',
    );

    final formKey = GlobalKey<FormState>();
    final isEditing = pet != null;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          title: Text(isEditing ? 'Edit Pet' : 'Add New Pet'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  formField(nameController, 'Pet Name'),
                  formField(typeController, 'Pet Type'),
                  formField(breedController, 'Breed'),
                  formField(ageController, 'Age'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF78977A),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final data = {
                  'name': nameController.text.trim(),
                  'type': typeController.text.trim(),
                  'breed': breedController.text.trim(),
                  'age': ageController.text.trim(),
                };

                if (isEditing) {
                  await DatabaseHelper.instance.updatePet(
                    pet['id'] as int,
                    data,
                  );
                } else {
                  await DatabaseHelper.instance.insertPet(data);
                }

                if (!dialogContext.mounted) return;

                Navigator.pop(dialogContext);
                await loadPets();
              },
              child: Text(isEditing ? 'Save Changes' : 'Add Pet'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    typeController.dispose();
    breedController.dispose();
    ageController.dispose();
  }

  Widget formField(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label cannot be empty';
          }
          return null;
        },
      ),
    );
  }

  Future<void> deletePet(Map<String, dynamic> pet) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Pet'),
          content: Text(
            'Are you sure you want to delete ${pet['name']}?',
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
      await DatabaseHelper.instance.deletePet(pet['id'] as int);
      await loadPets();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        title: Text(
          'My Pets',
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showPetForm(),
        backgroundColor: const Color(0xFF78977A),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF78977A),
              ),
            )
          : pets.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.pets,
                          size: 65,
                          color: Color(0xFF78977A),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'No pets yet',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Add your first pet and start organizing its care.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: () => showPetForm(),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Pet'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadPets,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(18),
                    itemCount: pets.length,
                    itemBuilder: (context, index) {
                      final pet = pets[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 13),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE6EDE4),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Icon(
                                pet['type'].toString().toLowerCase() == 'cat'
                                    ? Icons.pets
                                    : Icons.cruelty_free,
                                color: darkGreen,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pet['name'] ?? '',
                                    style: TextStyle(
                                      color: darkGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${pet['type']} • ${pet['breed']}',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Age: ${pet['age']}',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') {
                                  showPetForm(pet: pet);
                                } else if (value == 'delete') {
                                  deletePet(pet);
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
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
