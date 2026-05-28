import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/design_system.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Admin Dashboard — ብር Gebeya
//
//  Screens/tabs:
//   1. Overview      — key metrics, pending actions
//   2. T-Bills       — publish new T-Bills, manage existing listings
//   3. Users         — list users, KYC approval, suspend
//   4. Transactions  — all platform transactions
//
//  The Admin screen is separate from the user AppNavigationShell and
//  should only be navigated to from a privileged login flow.
// ─────────────────────────────────────────────────────────────────────────────

// ── Data Models ──────────────────────────────────────────────────────────────

enum TBillStatus { active, expired, draft }

class AdminTBill {
  final String id;
  String title;
  double yieldRate;
  double minInvestment;
  int termInDays;
  DateTime publishDate;
  DateTime expiryDate;
  String detail;
  TBillStatus status;
  double totalRaised;
  int investorCount;

  AdminTBill({
    required this.id,
    required this.title,
    required this.yieldRate,
    required this.minInvestment,
    required this.termInDays,
    required this.publishDate,
    required this.expiryDate,
    required this.detail,
    this.status = TBillStatus.active,
    this.totalRaised = 0,
    this.investorCount = 0,
  });
}

class AdminUser {
  final String id;
  final String name;
  final String phone;
  final String kycStatus; // 'verified', 'pending', 'rejected'
  final double totalInvested;
  final DateTime joinDate;
  bool isSuspended;

  AdminUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.kycStatus,
    required this.totalInvested,
    required this.joinDate,
    this.isSuspended = false,
  });
}

class AdminTransaction {
  final String id;
  final String userName;
  final String type; // 'invest', 'redeem', 'deposit'
  final double amount;
  final DateTime date;
  final String status; // 'completed', 'pending', 'failed'
  final String tbillTitle;

  const AdminTransaction({
    required this.id,
    required this.userName,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
    required this.tbillTitle,
  });
}

// ── Sample data ───────────────────────────────────────────────────────────────

final _sampleTBills = [
  AdminTBill(
    id: 't1',
    title: '91-Day T-Bill (June 2026)',
    yieldRate: 9.2,
    minInvestment: 1000,
    termInDays: 91,
    publishDate: DateTime(2026, 6, 1),
    expiryDate: DateTime(2026, 8, 31),
    detail:
        'Government-backed 91-day treasury bill issued by the National Bank of Ethiopia. Fixed yield, principal protected.',
    status: TBillStatus.active,
    totalRaised: 4_200_000,
    investorCount: 318,
  ),
  AdminTBill(
    id: 't2',
    title: '28-Day T-Bill (May 2026)',
    yieldRate: 8.5,
    minInvestment: 500,
    termInDays: 28,
    publishDate: DateTime(2026, 5, 1),
    expiryDate: DateTime(2026, 5, 29),
    detail:
        'Short-term 28-day Treasury Bill. Auto-rolls at maturity unless the user opts to redeem.',
    status: TBillStatus.expired,
    totalRaised: 1_800_000,
    investorCount: 145,
  ),
];

final _sampleUsers = [
  AdminUser(
    id: 'u1',
    name: 'Abebe Girma',
    phone: '+251 912 345 678',
    kycStatus: 'verified',
    totalInvested: 15_000,
    joinDate: DateTime(2026, 4, 10),
  ),
  AdminUser(
    id: 'u2',
    name: 'Tigist Haile',
    phone: '+251 913 456 789',
    kycStatus: 'pending',
    totalInvested: 0,
    joinDate: DateTime(2026, 5, 22),
  ),
  AdminUser(
    id: 'u3',
    name: 'Dawit Alemu',
    phone: '+251 911 222 333',
    kycStatus: 'verified',
    totalInvested: 32_500,
    joinDate: DateTime(2026, 3, 5),
  ),
  AdminUser(
    id: 'u4',
    name: 'Sara Bekele',
    phone: '+251 918 765 432',
    kycStatus: 'rejected',
    totalInvested: 0,
    joinDate: DateTime(2026, 5, 18),
  ),
];

final _sampleTxns = [
  AdminTransaction(
    id: 'tx1',
    userName: 'Abebe Girma',
    type: 'invest',
    amount: 5000,
    date: DateTime(2026, 5, 27, 9, 42),
    status: 'completed',
    tbillTitle: '91-Day T-Bill',
  ),
  AdminTransaction(
    id: 'tx2',
    userName: 'Dawit Alemu',
    type: 'invest',
    amount: 10000,
    date: DateTime(2026, 5, 26, 14, 10),
    status: 'completed',
    tbillTitle: '91-Day T-Bill',
  ),
  AdminTransaction(
    id: 'tx3',
    userName: 'Tigist Haile',
    type: 'deposit',
    amount: 2000,
    date: DateTime(2026, 5, 25, 11, 5),
    status: 'pending',
    tbillTitle: '—',
  ),
  AdminTransaction(
    id: 'tx4',
    userName: 'Abebe Girma',
    type: 'redeem',
    amount: 5312,
    date: DateTime(2026, 5, 20, 8, 0),
    status: 'completed',
    tbillTitle: '28-Day T-Bill',
  ),
];

// ── Admin Dashboard Shell ─────────────────────────────────────────────────────

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tab = 0;

  // Mutable copies of sample data for live edits in the demo
  late List<AdminTBill> _tbills;
  late List<AdminUser> _users;

  @override
  void initState() {
    super.initState();
    _tbills = List.from(_sampleTBills);
    _users = List.from(_sampleUsers);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = ['Overview', 'T-Bills', 'Users', 'Transactions'];

    return Scaffold(
      backgroundColor: BirrTheme.background,
      appBar: AppBar(
        backgroundColor: BirrTheme.surfaceContainerLowest,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: BirrTheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Icon(
                  Icons.shield_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('Admin Panel', style: BirrTheme.getHeadlineMd(context)),
            const Spacer(),
            _StatusChip(label: 'Super Admin', color: BirrTheme.primary),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: List.generate(tabs.length, (i) {
                final active = _tab == i;
                return GestureDetector(
                  onTap: () => setState(() => _tab = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8, bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? BirrTheme.primary
                          : BirrTheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tabs[i],
                      style: BirrTheme.getLabelBold().copyWith(
                        color: active
                            ? Colors.white
                            : BirrTheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          _OverviewTab(tbills: _tbills, users: _users),
          _TBillsTab(
            tbills: _tbills,
            onAdd: (t) => setState(() => _tbills.insert(0, t)),
            onUpdate: (t) => setState(() {
              final idx = _tbills.indexWhere((x) => x.id == t.id);
              if (idx >= 0) _tbills[idx] = t;
            }),
            onDelete: (id) =>
                setState(() => _tbills.removeWhere((t) => t.id == id)),
          ),
          _UsersTab(
            users: _users,
            onToggleSuspend: (id) => setState(() {
              final userIndex = _users.indexWhere((u) => u.id == id);
              if (userIndex != -1) {
                _users[userIndex].isSuspended = !_users[userIndex].isSuspended;
              }
            }),
            onApproveKyc: (id) => setState(() {
              final userIndex = _users.indexWhere((u) => u.id == id);
              if (userIndex != -1) {
                // In real app: call backend
              }
            }),
          ),
          const _TransactionsTab(),
        ],
      ),
    );
  }
}

// ── Tab 1: Overview ───────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final List<AdminTBill> tbills;
  final List<AdminUser> users;

  const _OverviewTab({required this.tbills, required this.users});

  @override
  Widget build(BuildContext context) {
    final totalRaised = tbills.fold(0.0, (s, t) => s + t.totalRaised);
    final activeBills = tbills
        .where((t) => t.status == TBillStatus.active)
        .length;
    final pendingKyc = users.where((u) => u.kycStatus == 'pending').length;
    final totalUsers = users.length;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Platform Overview', style: BirrTheme.getHeadlineLg(context)),
        const SizedBox(height: 4),
        Text(
          'Live metrics · ${_fmtDate(DateTime.now())}',
          style: BirrTheme.getLabelMd(),
        ),
        const SizedBox(height: 20),

        // Metric grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            _MetricCard(
              label: 'Total Raised',
              value: 'ETB ${_fmtNum(totalRaised)}',
              icon: Icons.account_balance_outlined,
              color: BirrTheme.primary,
            ),
            _MetricCard(
              label: 'Total Users',
              value: '$totalUsers',
              icon: Icons.people_outline,
              color: BirrTheme.secondary,
            ),
            _MetricCard(
              label: 'Active T-Bills',
              value: '$activeBills',
              icon: Icons.receipt_long_outlined,
              color: const Color(0xFF1A6FA0),
            ),
            _MetricCard(
              label: 'Pending KYC',
              value: '$pendingKyc',
              icon: Icons.pending_actions_outlined,
              color: pendingKyc > 0 ? BirrTheme.error : BirrTheme.primary,
            ),
          ],
        ),
        const SizedBox(height: 28),

        // Pending actions
        if (pendingKyc > 0) ...[
          _SectionTitle('Requires Attention'),
          const SizedBox(height: 12),
          _ActionBanner(
            icon: Icons.person_search_outlined,
            title:
                '$pendingKyc KYC verification${pendingKyc > 1 ? 's' : ''} pending',
            subtitle: 'Review submitted documents and approve or reject.',
            color: BirrTheme.error,
          ),
          const SizedBox(height: 24),
        ],

        // Recent T-Bills
        _SectionTitle('Recent T-Bills'),
        const SizedBox(height: 12),
        ...tbills.take(3).map((t) => _TBillSummaryRow(tbill: t)),
      ],
    );
  }
}

// ── Tab 2: T-Bills ────────────────────────────────────────────────────────────

class _TBillsTab extends StatelessWidget {
  final List<AdminTBill> tbills;
  final ValueChanged<AdminTBill> onAdd;
  final ValueChanged<AdminTBill> onUpdate;
  final ValueChanged<String> onDelete;

  const _TBillsTab({
    required this.tbills,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BirrTheme.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: BirrTheme.primary,
        onPressed: () async {
          final result = await Navigator.push<AdminTBill>(
            context,
            MaterialPageRoute(builder: (_) => const _TBillFormScreen()),
          );
          if (result != null) onAdd(result);
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Publish T-Bill',
          style: BirrTheme.getLabelBold().copyWith(color: Colors.white),
        ),
      ),
      body: tbills.isEmpty
          ? _EmptyState(
              icon: Icons.receipt_long_outlined,
              message:
                  'No T-Bills published yet.\nTap + to create the first one.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: tbills.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _TBillAdminCard(
                tbill: tbills[i],
                onEdit: () async {
                  final result = await Navigator.push<AdminTBill>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _TBillFormScreen(existing: tbills[i]),
                    ),
                  );
                  if (result != null) onUpdate(result);
                },
                onDelete: () => _confirmDelete(context, tbills[i].id, onDelete),
                onToggleStatus: () {
                  final t = tbills[i];
                  t.status = t.status == TBillStatus.active
                      ? TBillStatus.draft
                      : TBillStatus.active;
                  onUpdate(t);
                },
              ),
            ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    String id,
    ValueChanged<String> onDel,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: BirrTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BirrTheme.radiusLarge),
        ),
        title: Text(
          'Delete T-Bill?',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            color: BirrTheme.error,
          ),
        ),
        content: Text(
          'Active investors will be notified. This cannot be undone.',
          style: BirrTheme.getBodyMd(context),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              onDel(id);
            },
            style: FilledButton.styleFrom(backgroundColor: BirrTheme.error),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── T-Bill Publish / Edit Form ────────────────────────────────────────────────

class _TBillFormScreen extends StatefulWidget {
  final AdminTBill? existing;
  const _TBillFormScreen({this.existing});

  @override
  State<_TBillFormScreen> createState() => _TBillFormScreenState();
}

class _TBillFormScreenState extends State<_TBillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _yieldCtrl;
  late final TextEditingController _minCtrl;
  late final TextEditingController _termCtrl;
  late final TextEditingController _detailCtrl;
  late DateTime _publishDate;
  late DateTime _expiryDate;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _yieldCtrl = TextEditingController(
      text: e != null ? e.yieldRate.toString() : '',
    );
    _minCtrl = TextEditingController(
      text: e != null ? e.minInvestment.toStringAsFixed(0) : '',
    );
    _termCtrl = TextEditingController(
      text: e != null ? e.termInDays.toString() : '',
    );
    _detailCtrl = TextEditingController(text: e?.detail ?? '');
    _publishDate = e?.publishDate ?? DateTime.now();
    _expiryDate = e?.expiryDate ?? DateTime.now().add(const Duration(days: 91));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _yieldCtrl.dispose();
    _minCtrl.dispose();
    _termCtrl.dispose();
    _detailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext ctx, bool isPublish) async {
    final picked = await showDatePicker(
      context: ctx,
      initialDate: isPublish ? _publishDate : _expiryDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (_, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: BirrTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        if (isPublish) {
          _publishDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_expiryDate.isBefore(_publishDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expiry must be after publish date'),
          backgroundColor: BirrTheme.error,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final tbill = AdminTBill(
      id: _isEdit
          ? widget.existing!.id
          : 'tbill_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      yieldRate: double.parse(_yieldCtrl.text),
      minInvestment: double.parse(_minCtrl.text),
      termInDays: int.parse(_termCtrl.text),
      publishDate: _publishDate,
      expiryDate: _expiryDate,
      detail: _detailCtrl.text.trim(),
      status: _isEdit ? widget.existing!.status : TBillStatus.active,
      totalRaised: _isEdit ? widget.existing!.totalRaised : 0,
      investorCount: _isEdit ? widget.existing!.investorCount : 0,
    );
    Navigator.pop(context, tbill);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BirrTheme.background,
      appBar: AppBar(
        backgroundColor: BirrTheme.surfaceContainerLowest,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: BirrTheme.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? 'Edit T-Bill' : 'Publish New T-Bill',
          style: BirrTheme.getHeadlineMd(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: BirrTheme.primary.withAlpha((0.07 * 255).round()),
                  borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
                  border: Border.all(
                    color: BirrTheme.primary.withAlpha((0.2 * 255).round()),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: BirrTheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Published T-Bills are immediately visible to all verified users. '
                        'Once investors subscribe, yield rate and term cannot be changed.',
                        style: BirrTheme.getLabelMd(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _AdminSectionLabel('T-Bill Details'),
              const SizedBox(height: 14),

              _AdminField(
                ctrl: _titleCtrl,
                label: 'Title',
                hint: 'e.g. 91-Day T-Bill (June 2026)',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),

              _AdminField(
                ctrl: _detailCtrl,
                label: 'Description / Detail',
                hint: 'Describe the instrument, terms, backing...',
                maxLines: 4,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 24),

              _AdminSectionLabel('Financial Terms'),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _AdminField(
                      ctrl: _yieldCtrl,
                      label: 'Annual Yield %',
                      hint: '9.2',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      validator: (v) {
                        final n = double.tryParse(v ?? '');
                        if (n == null || n <= 0 || n > 100) {
                          return 'Invalid yield';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AdminField(
                      ctrl: _termCtrl,
                      label: 'Term (days)',
                      hint: '91',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n <= 0) return 'Invalid term';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              _AdminField(
                ctrl: _minCtrl,
                label: 'Minimum Investment (ETB)',
                hint: '1000',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  if (n == null || n < 100) return 'Min 100 ETB';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              _AdminSectionLabel('Publication Window'),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _DatePickerTile(
                      label: 'Publish Date',
                      date: _publishDate,
                      onTap: () => _pickDate(context, true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DatePickerTile(
                      label: 'Expiry Date',
                      date: _expiryDate,
                      onTap: () => _pickDate(context, false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: BirrTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        BirrTheme.radiusLarge,
                      ),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          _isEdit ? 'Save Changes' : 'Publish T-Bill',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Tab 3: Users ──────────────────────────────────────────────────────────────

class _UsersTab extends StatefulWidget {
  final List<AdminUser> users;
  final ValueChanged<String> onToggleSuspend;
  final ValueChanged<String> onApproveKyc;

  const _UsersTab({
    required this.users,
    required this.onToggleSuspend,
    required this.onApproveKyc,
  });

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  String _filter = 'all'; // all | verified | pending | rejected

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'all'
        ? widget.users
        : widget.users.where((u) => u.kycStatus == _filter).toList();

    return Column(
      children: [
        // Filter chips
        Container(
          color: BirrTheme.surfaceContainerLowest,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['all', 'verified', 'pending', 'rejected'].map((f) {
                final active = _filter == f;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? BirrTheme.primary
                          : BirrTheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      f[0].toUpperCase() + f.substring(1),
                      style: BirrTheme.getLabelBold().copyWith(
                        color: active
                            ? Colors.white
                            : BirrTheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),

        Expanded(
          child: filtered.isEmpty
              ? _EmptyState(
                  icon: Icons.people_outline,
                  message: 'No users in this category.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (_, i) => _UserAdminCard(
                    user: filtered[i],
                    onToggleSuspend: () =>
                        widget.onToggleSuspend(filtered[i].id),
                    onApproveKyc: () => widget.onApproveKyc(filtered[i].id),
                  ),
                ),
        ),
      ],
    );
  }
}

// ── Tab 4: Transactions ───────────────────────────────────────────────────────

class _TransactionsTab extends StatelessWidget {
  const _TransactionsTab();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _sampleTxns.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _TxnAdminCard(txn: _sampleTxns[i]),
    );
  }
}

// ── Card Widgets ──────────────────────────────────────────────────────────────

class _TBillAdminCard extends StatelessWidget {
  final AdminTBill tbill;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;

  const _TBillAdminCard({
    required this.tbill,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = tbill.status == TBillStatus.active
        ? BirrTheme.primary
        : tbill.status == TBillStatus.expired
        ? BirrTheme.error
        : BirrTheme.secondary;
    final statusLabel =
        tbill.status.name[0].toUpperCase() + tbill.status.name.substring(1);

    return Container(
      decoration: BoxDecoration(
        color: BirrTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BirrTheme.radiusLarge),
        border: Border.all(
          color: BirrTheme.outlineVariant.withAlpha((0.5 * 255).round()),
        ),
        boxShadow: BirrTheme.softShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: BirrTheme.primary.withAlpha((0.1 * 255).round()),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.account_balance_outlined,
                      color: BirrTheme.primary,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tbill.title,
                        style: BirrTheme.getLabelBold().copyWith(
                          color: BirrTheme.onSurface,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _StatusChip(label: statusLabel, color: statusColor),
                          const SizedBox(width: 6),
                          _StatusChip(
                            label: '${tbill.yieldRate}% yield',
                            color: BirrTheme.secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: BirrTheme.onSurfaceVariant,
                  ),
                  onSelected: (v) {
                    if (v == 'edit') onEdit();
                    if (v == 'delete') onDelete();
                    if (v == 'toggle') onToggleStatus();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(
                        tbill.status == TBillStatus.active
                            ? 'Pause'
                            : 'Activate',
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(color: BirrTheme.error),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: BirrTheme.outlineVariant),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _MiniStat(
                  label: 'Min',
                  value: 'ETB ${tbill.minInvestment.toStringAsFixed(0)}',
                ),
                _MiniStat(label: 'Term', value: '${tbill.termInDays} days'),
                _MiniStat(
                  label: 'Raised',
                  value: 'ETB ${_fmtNum(tbill.totalRaised)}',
                ),
                _MiniStat(label: 'Investors', value: '${tbill.investorCount}'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 12,
                  color: BirrTheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_fmtDate(tbill.publishDate)} → ${_fmtDate(tbill.expiryDate)}',
                  style: BirrTheme.getLabelMd(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserAdminCard extends StatelessWidget {
  final AdminUser user;
  final VoidCallback onToggleSuspend;
  final VoidCallback onApproveKyc;

  const _UserAdminCard({
    required this.user,
    required this.onToggleSuspend,
    required this.onApproveKyc,
  });

  @override
  Widget build(BuildContext context) {
    final kycColor = user.kycStatus == 'verified'
        ? BirrTheme.primary
        : user.kycStatus == 'pending'
        ? BirrTheme.secondary
        : BirrTheme.error;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BirrTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BirrTheme.radiusLarge),
        border: Border.all(
          color: user.isSuspended
              ? BirrTheme.error.withAlpha((0.3 * 255).round())
              : BirrTheme.outlineVariant.withAlpha((0.5 * 255).round()),
        ),
        boxShadow: BirrTheme.softShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: BirrTheme.primary.withAlpha((0.1 * 255).round()),
                ),
                child: Center(
                  child: Text(
                    user.name
                        .split(' ')
                        .map((p) => p[0])
                        .take(2)
                        .join()
                        .toUpperCase(),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      color: BirrTheme.primary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: BirrTheme.getLabelBold().copyWith(
                        color: BirrTheme.onSurface,
                        fontSize: 14,
                      ),
                    ),
                    Text(user.phone, style: BirrTheme.getLabelMd()),
                  ],
                ),
              ),
              _StatusChip(
                label:
                    user.kycStatus[0].toUpperCase() +
                    user.kycStatus.substring(1),
                color: kycColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: BirrTheme.outlineVariant),
          const SizedBox(height: 10),
          Row(
            children: [
              _MiniStat(
                label: 'Invested',
                value: 'ETB ${_fmtNum(user.totalInvested)}',
              ),
              _MiniStat(label: 'Joined', value: _fmtDate(user.joinDate)),
              const Spacer(),
              if (user.kycStatus == 'pending')
                TextButton.icon(
                  onPressed: onApproveKyc,
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: const Text('Approve KYC'),
                  style: TextButton.styleFrom(
                    foregroundColor: BirrTheme.primary,
                    textStyle: BirrTheme.getLabelBold().copyWith(fontSize: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: onToggleSuspend,
                style: TextButton.styleFrom(
                  foregroundColor: user.isSuspended
                      ? BirrTheme.primary
                      : BirrTheme.error,
                  textStyle: BirrTheme.getLabelBold().copyWith(fontSize: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                child: Text(user.isSuspended ? 'Unsuspend' : 'Suspend'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TxnAdminCard extends StatelessWidget {
  final AdminTransaction txn;
  const _TxnAdminCard({required this.txn});

  @override
  Widget build(BuildContext context) {
    final typeIcon = txn.type == 'invest'
        ? Icons.trending_up
        : txn.type == 'redeem'
        ? Icons.savings_outlined
        : Icons.account_balance_wallet_outlined;
    final statusColor = txn.status == 'completed'
        ? BirrTheme.primary
        : txn.status == 'pending'
        ? BirrTheme.secondary
        : BirrTheme.error;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BirrTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
        border: Border.all(
          color: BirrTheme.outlineVariant.withAlpha((0.5 * 255).round()),
        ),
        boxShadow: BirrTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: BirrTheme.primary.withAlpha((0.08 * 255).round()),
            ),
            child: Icon(typeIcon, color: BirrTheme.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.userName,
                  style: BirrTheme.getLabelBold().copyWith(
                    color: BirrTheme.onSurface,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${txn.type[0].toUpperCase()}${txn.type.substring(1)} · ${txn.tbillTitle}',
                  style: BirrTheme.getLabelMd(),
                ),
                Text(_fmtDateTime(txn.date), style: BirrTheme.getLabelMd()),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'ETB ${_fmtNum(txn.amount)}',
                style: BirrTheme.getLabelBold().copyWith(
                  color: BirrTheme.onSurface,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              _StatusChip(
                label: txn.status[0].toUpperCase() + txn.status.substring(1),
                color: statusColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Micro widgets ─────────────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BirrTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BirrTheme.radiusLarge),
        border: Border.all(
          color: BirrTheme.outlineVariant.withAlpha((0.4 * 255).round()),
        ),
        boxShadow: BirrTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: BirrTheme.onSurface,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: BirrTheme.getLabelMd()),
        ],
      ),
    );
  }
}

class _ActionBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _ActionBanner({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha((0.07 * 255).round()),
        borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
        border: Border.all(color: color.withAlpha((0.25 * 255).round())),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: BirrTheme.getLabelBold().copyWith(
                    color: BirrTheme.onSurface,
                    fontSize: 13,
                  ),
                ),
                Text(subtitle, style: BirrTheme.getLabelMd()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TBillSummaryRow extends StatelessWidget {
  final AdminTBill tbill;
  const _TBillSummaryRow({required this.tbill});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: BirrTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
        border: Border.all(
          color: BirrTheme.outlineVariant.withAlpha((0.4 * 255).round()),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              tbill.title,
              style: BirrTheme.getLabelBold().copyWith(
                fontSize: 13,
                color: BirrTheme.onSurface,
              ),
            ),
          ),
          Text(
            '${tbill.yieldRate}%',
            style: BirrTheme.getLabelBold().copyWith(
              color: BirrTheme.primary,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          _StatusChip(
            label: tbill.status.name,
            color: tbill.status == TBillStatus.active
                ? BirrTheme.primary
                : BirrTheme.error,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha((0.1 * 255).round()),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: BirrTheme.getLabelBold().copyWith(color: color, fontSize: 11),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: BirrTheme.getLabelMd()),
          Text(
            value,
            style: BirrTheme.getLabelBold().copyWith(
              fontSize: 12,
              color: BirrTheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const _AdminField({
    required this.ctrl,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: BirrTheme.getBodyMd(context),
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}

class _AdminSectionLabel extends StatelessWidget {
  final String text;
  const _AdminSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: BirrTheme.getLabelBold().copyWith(
        color: BirrTheme.onSurfaceVariant,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(BirrTheme.radiusMedium),
          border: Border.all(color: BirrTheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: BirrTheme.getLabelMd()),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: BirrTheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  _fmtDate(date),
                  style: BirrTheme.getLabelBold().copyWith(
                    fontSize: 13,
                    color: BirrTheme.onSurface,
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

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: BirrTheme.outlineVariant),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: BirrTheme.getBodyMd(
              context,
            ).copyWith(color: BirrTheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: BirrTheme.getHeadlineMd(context).copyWith(fontSize: 16),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

String _fmtNum(double v) {
  if (v >= 1_000_000) return '${(v / 1_000_000).toStringAsFixed(1)}M';
  if (v >= 1_000) return '${(v / 1_000).toStringAsFixed(1)}K';
  return v.toStringAsFixed(0);
}

String _fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String _fmtDateTime(DateTime d) =>
    '${_fmtDate(d)}, ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
