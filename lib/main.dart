import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'student.dart';
import 'student_service.dart';
import 'storage_lab.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  runApp(const HassansLearningApp());
}

class HassansLearningApp extends StatelessWidget {
  const HassansLearningApp({
    super.key,
    this.studentService = const StudentService(),
  });

  final StudentService studentService;

  @override
  Widget build(BuildContext context) {
    const forest = Color(0xFF245B4A);
    return MaterialApp(
      title: "Hassan's Learning",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE3DD)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE3DD)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: forest, width: 1.5),
          ),
        ),
      ),
      home: ProductListPage(studentService: studentService),
    );
  }
}

class Product {
  const Product({
    required this.name,
    required this.category,
    required this.price,
    required this.duration,
    required this.icon,
    required this.color,
  });

  final String name;
  final String category;
  final String price;
  final String duration;
  final IconData icon;
  final Color color;
}

const products = <Product>[
  Product(
    name: 'Flutter Foundations',
    category: 'MOBILE DEVELOPMENT',
    price: 'Free',
    duration: '6 weeks',
    icon: Icons.phone_android_rounded,
    color: Color(0xFFDCEBE3),
  ),
  Product(
    name: 'Web Design Basics',
    category: 'DESIGN',
    price: 'Free',
    duration: '4 weeks',
    icon: Icons.web_rounded,
    color: Color(0xFFE6E2F2),
  ),
  Product(
    name: 'Python for Everyone',
    category: 'PROGRAMMING',
    price: 'Free',
    duration: '8 weeks',
    icon: Icons.code_rounded,
    color: Color(0xFFF2E7D7),
  ),
  Product(
    name: 'Digital Marketing',
    category: 'BUSINESS',
    price: 'Free',
    duration: '5 weeks',
    icon: Icons.campaign_outlined,
    color: Color(0xFFF1DFDF),
  ),
  Product(
    name: 'Data Skills Starter',
    category: 'DATA',
    price: 'Free',
    duration: '7 weeks',
    icon: Icons.query_stats_rounded,
    color: Color(0xFFDDE8F0),
  ),
  Product(
    name: 'Creative Writing',
    category: 'WRITING',
    price: 'Free',
    duration: '3 weeks',
    icon: Icons.edit_note_rounded,
    color: Color(0xFFF0E8D7),
  ),
  Product(
    name: 'Introduction to AI',
    category: 'TECHNOLOGY',
    price: 'Free',
    duration: '4 weeks',
    icon: Icons.auto_awesome_outlined,
    color: Color(0xFFE0E8DE),
  ),
  Product(
    name: 'Career Readiness',
    category: 'CAREER',
    price: 'Free',
    duration: '2 weeks',
    icon: Icons.work_outline_rounded,
    color: Color(0xFFE9E1E9),
  ),
];

class ProductListPage extends StatefulWidget {
  const ProductListPage({
    super.key,
    this.studentService = const StudentService(),
  });

  final StudentService studentService;

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  int _selectedIndex = 0;
  late final List<Widget?> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [const ProductCatalogView(), null, null, null];
  }

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
      _pages[index] ??= switch (index) {
        0 => const ProductCatalogView(),
        1 => const ContactsPage(),
        2 => StudentsPage(service: widget.studentService),
        _ => const StorageLabPage(),
      };
    });
  }

  void _openRegistration() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const RegistrationPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Hassan's Learning",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF183D32),
          ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('open-contacts'),
            tooltip: 'Community contacts',
            onPressed: () => _selectPage(1),
            icon: const Icon(Icons.contacts_outlined),
          ),
          TextButton(
            key: const ValueKey('open-registration'),
            onPressed: _openRegistration,
            child: const Text('Register'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildDrawer(),
      body: IndexedStack(
        index: _selectedIndex,
        children: [for (final page in _pages) page ?? const SizedBox.shrink()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _selectPage,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.contacts_outlined),
            label: 'Contacts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            label: 'Students',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storage_outlined),
            label: 'Storage',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('register-fab'),
        onPressed: _openRegistration,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Register'),
      ),
    );
  }

  Widget _buildDrawer() {
    return NavigationDrawer(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        Navigator.of(context).pop();
        _selectPage(index);
      },
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 16, 16),
          child: Text(
            "Hassan's Learning",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF183D32),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.grid_view_rounded),
          label: Text('Courses'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.contacts_outlined),
          label: Text('Contacts'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.school_outlined),
          label: Text('Students'),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.storage_outlined),
          label: Text('Storage'),
        ),
        const Divider(indent: 28, endIndent: 28),
        ListTile(
          leading: const Icon(Icons.person_add_alt_1_outlined),
          title: const Text('Registration'),
          onTap: () {
            Navigator.of(context).pop();
            _openRegistration();
          },
        ),
      ],
    );
  }
}

class ProductCatalogView extends StatelessWidget {
  const ProductCatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore courses',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFF183D32),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Find your next skill from ${products.length} free courses.',
                style: const TextStyle(color: Color(0xFF718078)),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 600
                  ? 3
                  : 2;
              return GridView.count(
                key: const ValueKey('product-grid'),
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
                children: products
                    .map(
                      (product) => ProductCard(
                        key: ValueKey('product-${product.name}'),
                        product: product,
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE6EBE6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: product.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  product.icon,
                  size: 44,
                  color: const Color(0xFF365B4A),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF718078),
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF24382E),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.duration,
                    style: const TextStyle(
                      color: Color(0xFF718078),
                      fontSize: 11,
                    ),
                  ),
                ),
                Text(
                  product.price,
                  style: const TextStyle(
                    color: Color(0xFF245B4A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class Contact {
  const Contact({required this.name, required this.phoneNumber});

  final String name;
  final String phoneNumber;

  String get firstLetter => name.trim()[0].toUpperCase();
}

const contacts = <Contact>[
  Contact(name: 'Hassan', phoneNumber: '+92 300 000 0001'),
  Contact(name: 'Hussain', phoneNumber: '+92 301 000 0002'),
  Contact(name: 'Ali', phoneNumber: '+92 302 000 0003'),
  Contact(name: 'Ahmad', phoneNumber: '+92 303 000 0004'),
  Contact(name: 'Usman', phoneNumber: '+92 304 000 0005'),
  Contact(name: 'Rubab', phoneNumber: '+92 305 000 0006'),
  Contact(name: 'Eshal', phoneNumber: '+92 306 000 0007'),
  Contact(name: 'Ayisha', phoneNumber: '+92 307 000 0008'),
];

class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  void _callContact(BuildContext context, Contact contact) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Calling ${contact.name} at ${contact.phoneNumber}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Contacts',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFF183D32),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${contacts.length} people in your community',
                style: const TextStyle(color: Color(0xFF718078)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            key: const ValueKey('contact-list'),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return ContactListTile(
                key: ValueKey('contact-${contact.name}'),
                contact: contact,
                onCall: () => _callContact(context, contact),
              );
            },
          ),
        ),
      ],
    );
  }
}

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key, this.service = const StudentService()});

  final StudentService service;

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  late Future<List<Student>> _studentsFuture;

  @override
  void initState() {
    super.initState();
    _studentsFuture = widget.service.fetchStudents();
  }

  void _retry() {
    setState(() {
      _studentsFuture = widget.service.fetchStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Students',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFF183D32),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Learner profiles from the online directory',
                style: TextStyle(color: Color(0xFF718078)),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Student>>(
            key: const ValueKey('students-future'),
            future: _studentsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 14),
                      Text('Loading students...'),
                    ],
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 42,
                          color: Color(0xFF718078),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Could not load students',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFF718078)),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          key: const ValueKey('retry-students'),
                          onPressed: _retry,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final loadedStudents = snapshot.data;
              if (loadedStudents == null || loadedStudents.isEmpty) {
                return const Center(child: Text('No student profiles found.'));
              }

              return OrientationBuilder(
                builder: (context, orientation) {
                  final columns = orientation == Orientation.landscape ? 2 : 1;
                  return GridView.count(
                    key: const ValueKey('student-grid'),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 8,
                    childAspectRatio: columns == 1 ? 3.8 : 2.8,
                    children: loadedStudents
                        .map(
                          (student) => StudentCard(
                            key: ValueKey('student-${student.id}'),
                            student: student,
                          ),
                        )
                        .toList(),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class StudentCard extends StatelessWidget {
  const StudentCard({required this.student, super.key});

  final Student student;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: Color(0xFFE6EBE6)),
      ),
      child: ListTile(
        key: ValueKey('student-tile-${student.name}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFDCEBE3),
          foregroundColor: const Color(0xFF245B4A),
          child: Text(student.name[0]),
        ),
        title: Text(
          student.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('ID ${student.id} · ${student.company}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => StudentDetailPage(student: student),
          ),
        ),
      ),
    );
  }
}

class StudentDetailPage extends StatelessWidget {
  const StudentDetailPage({required this.student, super.key});

  final Student student;

  void _showContactMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Contact ${student.name} at ${student.email}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        key: const ValueKey('student-detail-scroll'),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(student.name),
              background: Container(
                color: const Color(0xFF245B4A),
                child: Center(
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF245B4A),
                    child: Text(
                      student.name[0],
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Student profile',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF183D32),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _StudentInfoCard(
                    icon: Icons.badge_outlined,
                    label: 'Student ID',
                    value: '${student.id}',
                  ),
                  _StudentInfoCard(
                    icon: Icons.school_outlined,
                    label: 'Organization',
                    value: student.company,
                  ),
                  _StudentInfoCard(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: student.email,
                  ),
                  _StudentInfoCard(
                    icon: Icons.location_city_outlined,
                    label: 'City',
                    value: student.city,
                  ),
                  _StudentInfoCard(
                    icon: Icons.phone_outlined,
                    label: 'Phone number',
                    value: student.phoneNumber,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('student-contact-fab'),
        onPressed: () => _showContactMessage(context),
        tooltip: 'Contact ${student.name}',
        child: const Icon(Icons.mail_outline),
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('student-detail-back'),
              tooltip: 'Back to students',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
            ),
            const Text('Student details'),
          ],
        ),
      ),
    );
  }
}

class _StudentInfoCard extends StatelessWidget {
  const _StudentInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF245B4A)),
        title: Text(label, style: const TextStyle(fontSize: 12)),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }
}

class ContactListTile extends StatelessWidget {
  const ContactListTile({
    required this.contact,
    required this.onCall,
    super.key,
  });

  final Contact contact;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE6EBE6)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF245B4A),
              child: Text(
                contact.firstLetter,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: const TextStyle(
                      color: Color(0xFF24382E),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contact.phoneNumber,
                    style: const TextStyle(
                      color: Color(0xFF718078),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: ValueKey('call-${contact.name}'),
              onPressed: onCall,
              tooltip: 'Call ${contact.name}',
              color: const Color(0xFF245B4A),
              icon: const Icon(Icons.call_outlined),
            ),
          ],
        ),
      ),
    );
  }
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  static const _institutions = [
    "Hassan's Learning Academy",
    'Northstar University',
    'Lakeside Institute',
    'Meridian College',
    'Other institution',
  ];

  static const _memberships = [
    'Learning updates',
    'Career community',
    'Mentor circle',
  ];

  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _institution;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final fullName =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}';
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_outline,
          color: Color(0xFF245B4A),
          size: 44,
        ),
        title: const Text('You’re on your way'),
        content: Text(
          "Thanks, $fullName. Your Hassan's Learning registration is ready for "
          '${_institution ?? 'your institution'}.\n\n'
          'This demo keeps your details on this device and does not send them '
          'to a server.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 20,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBrand(),
                      const SizedBox(height: 26),
                      _buildFormCard(isWide),
                      const SizedBox(height: 22),
                      const Text(
                        "By creating an account, you agree to Hassan's "
                        'Learning community guidelines.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF748078),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF245B4A),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(width: 11),
            const Text(
              "Hassan's",
              style: TextStyle(
                color: Color(0xFF183D32),
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'LEARNING',
              style: TextStyle(
                color: Color(0xFF718078),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Your next chapter\nstarts here.',
          style: TextStyle(
            color: Color(0xFF183D32),
            fontSize: 34,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Create your learner profile and find a community that helps you grow.',
          style: TextStyle(color: Color(0xFF65736B), height: 1.5, fontSize: 15),
        ),
      ],
    );
  }

  Widget _buildFormCard(bool isWide) {
    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6EBE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C173C30),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create your account',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E382E),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'A few details are all we need to get started.',
              style: TextStyle(color: Color(0xFF718078), fontSize: 13),
            ),
            const SizedBox(height: 24),
            _sectionTitle(
              'Personal details',
              'Tell us a little about yourself',
            ),
            const SizedBox(height: 14),
            _fieldPair(
              isWide,
              _textField(
                keyName: 'first-name',
                label: 'First name',
                controller: _firstNameController,
                capitalization: TextCapitalization.words,
                validator: _validateName,
                autofillHint: AutofillHints.givenName,
              ),
              _textField(
                keyName: 'last-name',
                label: 'Last name',
                controller: _lastNameController,
                capitalization: TextCapitalization.words,
                validator: _validateName,
                autofillHint: AutofillHints.familyName,
              ),
            ),
            const SizedBox(height: 14),
            _fieldPair(
              isWide,
              _textField(
                keyName: 'email',
                label: 'Email address',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                capitalization: TextCapitalization.none,
                validator: _validateEmail,
                autofillHint: AutofillHints.email,
              ),
              _textField(
                keyName: 'phone',
                label: 'Phone number',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                capitalization: TextCapitalization.none,
                validator: _validatePhone,
                autofillHint: AutofillHints.telephoneNumber,
              ),
            ),
            const SizedBox(height: 14),
            _textField(
              keyName: 'address',
              label: 'Address',
              controller: _addressController,
              capitalization: TextCapitalization.words,
              validator: _validateAddress,
              autofillHint: AutofillHints.fullStreetAddress,
            ),
            const SizedBox(height: 24),
            _sectionTitle(
              'Learning profile',
              'Help us tailor your learning experience',
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              key: const ValueKey('institution'),
              initialValue: _institution,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Institution',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              hint: const Text('Choose your institution'),
              items: _institutions
                  .map(
                    (institution) => DropdownMenuItem(
                      value: institution,
                      child: Text(institution),
                    ),
                  )
                  .toList(),
              validator: (value) =>
                  value == null ? 'Select an institution' : null,
              onChanged: (value) => setState(() => _institution = value),
            ),
            const SizedBox(height: 20),
            _radioField(
              keyName: 'gender',
              label: 'Gender',
              options: const [
                'Woman',
                'Man',
                'Non-binary',
                'Prefer not to say',
              ],
            ),
            const SizedBox(height: 18),
            _radioField(
              keyName: 'degree',
              label: 'Highest degree completed',
              options: const [
                'High school',
                'Associate',
                'Bachelor’s',
                'Master’s',
                'Doctorate',
                'Other',
              ],
            ),
            const SizedBox(height: 18),
            _radioField(
              keyName: 'profession',
              label: 'Profession',
              options: const [
                'Student',
                'Educator',
                'Healthcare',
                'Business',
                'Other',
              ],
            ),
            const SizedBox(height: 22),
            _sectionTitle(
              'Stay connected',
              'Choose no memberships or subscribe to all three.',
            ),
            const SizedBox(height: 9),
            _membershipField(),
            const SizedBox(height: 20),
            _sectionTitle(
              'Secure your account',
              'Choose a unique password for your profile.',
            ),
            const SizedBox(height: 14),
            _fieldPair(
              isWide,
              _passwordField(
                keyName: 'password',
                label: 'Password',
                controller: _passwordController,
                hidden: _hidePassword,
                onToggle: () => setState(() => _hidePassword = !_hidePassword),
                validator: _validatePassword,
              ),
              _passwordField(
                keyName: 'confirm-password',
                label: 'Confirm password',
                controller: _confirmPasswordController,
                hidden: _hideConfirmPassword,
                onToggle: () => setState(
                  () => _hideConfirmPassword = !_hideConfirmPassword,
                ),
                validator: _validateConfirmation,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                key: const ValueKey('register-button'),
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF245B4A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Create learner account'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF294538),
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF78837D), fontSize: 12),
        ),
      ],
    );
  }

  Widget _fieldPair(bool isWide, Widget first, Widget second) {
    if (!isWide) {
      return Column(children: [first, const SizedBox(height: 14), second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 14),
        Expanded(child: second),
      ],
    );
  }

  Widget _textField({
    required String keyName,
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.sentences,
    String? autofillHint,
  }) {
    return TextFormField(
      key: ValueKey(keyName),
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      autofillHints: autofillHint == null ? null : [autofillHint],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: keyName == 'address',
      ),
      validator: validator,
    );
  }

  Widget _passwordField({
    required String keyName,
    required String label,
    required TextEditingController controller,
    required bool hidden,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      key: ValueKey(keyName),
      controller: controller,
      obscureText: hidden,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      autofillHints: keyName == 'password'
          ? const [AutofillHints.newPassword]
          : null,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          tooltip: hidden ? 'Show $label' : 'Hide $label',
          onPressed: onToggle,
          icon: Icon(
            hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: validator,
    );
  }

  Widget _radioField({
    required String keyName,
    required String label,
    required List<String> options,
  }) {
    return FormField<String>(
      key: ValueKey(keyName),
      validator: (value) => value == null ? 'Choose one option' : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF33483C),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 5),
            RadioGroup<String>(
              groupValue: field.value,
              onChanged: field.didChange,
              child: Wrap(
                spacing: 4,
                runSpacing: 0,
                children: options.map((option) {
                  final optionKey = option
                      .toLowerCase()
                      .replaceAll(RegExp('[^a-z0-9]+'), '-')
                      .replaceAll(RegExp(r'^-|-$'), '');
                  return InkWell(
                    key: ValueKey('$keyName-$optionKey'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => field.didChange(option),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<String>(value: option),
                          Text(
                            option,
                            style: const TextStyle(
                              color: Color(0xFF4F5F55),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _membershipField() {
    return FormField<Set<String>>(
      key: const ValueKey('memberships'),
      initialValue: const <String>{},
      validator: (value) {
        final count = value?.length ?? 0;
        if (count != 0 && count != _memberships.length) {
          return 'Select none or all ${_memberships.length} memberships';
        }
        return null;
      },
      builder: (field) {
        final selected = field.value ?? const <String>{};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ..._memberships.map((membership) {
              final isSelected = selected.contains(membership);
              final membershipKey =
                  'membership-${membership.toLowerCase().replaceAll(' ', '-')}';
              void updateMembership(bool? checked) {
                final updated = Set<String>.from(
                  field.value ?? const <String>{},
                );
                if (checked ?? false) {
                  updated.add(membership);
                } else {
                  updated.remove(membership);
                }
                field.didChange(updated);
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Checkbox(
                      key: ValueKey(membershipKey),
                      value: isSelected,
                      onChanged: updateMembership,
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => updateMembership(!isSelected),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 4,
                        ),
                        child: Text(
                          membership,
                          style: const TextStyle(
                            color: Color(0xFF4F5F55),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'This field is required';
    if (name.length < 2 || RegExp(r'\d').hasMatch(name)) {
      return 'Enter a valid name';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    final validEmail = RegExp(
      r"^[A-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?(?:\.[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?)+$",
      caseSensitive: false,
    );
    if (!validEmail.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\+?[0-9 ()-]+$').hasMatch(phone)) {
      return 'Enter a valid phone number';
    }
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Use between 7 and 15 digits';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    final address = value?.trim() ?? '';
    if (address.isEmpty) return 'Address is required';
    if (address.length < 5) return 'Enter a complete address';
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required';
    if (password.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'\d').hasMatch(password)) {
      return 'Include at least one letter and one number';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }
}
