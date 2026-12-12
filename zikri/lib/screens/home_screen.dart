import 'package:flutter/material.dart';
import '../models/dhikr.dart';
import '../services/dhikr_storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DhikrStorage _storage = DhikrStorage();
  final List<Dhikr> _dhikrs = [];
  bool _loading = true;

  static const Color _gold = Color(0xFFD8BD78);
  static const Color _card = Color(0xFF183D32);

  @override
  void initState() {
    super.initState();
    _loadDhikrs();
  }

  // تحميل القائمة المحفوظة، أو إنشاء الأذكار الأربعة أول مرة.
  Future<void> _loadDhikrs() async {
    final saved = await _storage.load();
    if (!mounted) return;

    setState(() {
      _dhikrs
        ..clear()
        ..addAll(saved ?? [
          Dhikr(id: 'hamd', name: 'الحمد لله'),
          Dhikr(id: 'istighfar', name: 'أستغفر الله'),
          Dhikr(id: 'tahlil', name: 'لا إله إلا الله'),
          Dhikr(id: 'takbir', name: 'الله أكبر'),
        ]);
      _loading = false;
    });

    if (saved == null) await _save();
  }

  Future<void> _save() => _storage.save(_dhikrs);

  // زيادة عداد الذكر الذي ضغط المستخدم على مساحته فقط.
  Future<void> _increment(Dhikr dhikr) async {
    setState(() => dhikr.count++);
    await _save();
  }

  // تصفير عداد ذكر واحد دون التأثير على بقية الأذكار.
  Future<void> _reset(Dhikr dhikr) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF183D32),
        title: const Text('تصفير العداد؟', textAlign: TextAlign.right),
        content: Text(
          'هل تريد تصفير عداد «${dhikr.name}» فقط؟',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تصفير'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => dhikr.count = 0);
      await _save();
    }
  }

  // نافذة موحدة لإضافة ذكر جديد أو تعديل ذكر موجود.
  Future<void> _editDhikr({Dhikr? dhikr}) async {
    final nameController = TextEditingController(text: dhikr?.name ?? '');
    final targetController = TextEditingController(
      text: (dhikr == null || dhikr.target == 0) ? '' : '${dhikr.target}',
    );

    final result = await showDialog<_DhikrFormResult>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF183D32),
          title: Text(dhikr == null ? 'إضافة ذكر' : 'تعديل الذكر'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'اسم الذكر',
                  hintText: 'مثلاً: سبحان الله',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: targetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الهدف (اختياري)',
                  hintText: 'مثلاً: 33',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                final parsedTarget = int.tryParse(targetController.text.trim());
                Navigator.pop(
                  context,
                  _DhikrFormResult(
                    name: name,
                    target: (parsedTarget != null && parsedTarget > 0)
                        ? parsedTarget
                        : 0,
                  ),
                );
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;

    setState(() {
      if (dhikr == null) {
        _dhikrs.add(Dhikr(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: result.name,
          target: result.target,
        ));
      } else {
        dhikr.name = result.name;
        dhikr.target = result.target;
      }
    });
    await _save();
  }

  Future<void> _deleteDhikr(Dhikr dhikr) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF183D32),
        title: const Text('حذف الذكر؟', textAlign: TextAlign.right),
        content: Text(
          'سيتم حذف «${dhikr.name}» والعداد الخاص به.',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _dhikrs.removeWhere((item) => item.id == dhikr.id));
      await _save();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ذِكري', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(
                'رفيقك اليومي للذكر',
                style: TextStyle(fontSize: 11, color: Color(0xFFB8CBBF)),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'إضافة ذكر',
              onPressed: () => _editDhikr(),
              icon: const Icon(Icons.add_circle_outline, color: _gold, size: 28),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: _gold))
            : _dhikrs.isEmpty
                ? _emptyState()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: [
                      _introPanel(),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'أذكاري',
                              style: TextStyle(
                                color: Color(0xFFF5EBD2),
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${_dhikrs.length} أذكار',
                            style: const TextStyle(color: Color(0xFFB8CBBF)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // عرض الأذكار ضمن شبكة من عمودين: ذكران في كل صف.
                      // كل بطاقة تحتفظ بكائنها وعدادها المستقل.
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _dhikrs.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (context, index) =>
                            _dhikrCard(_dhikrs[index]),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => _editDhikr(),
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة ذكر جديد'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _gold,
                          side: const BorderSide(color: Color(0xFF557568)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _introPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF204B3D), Color(0xFF142F27)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: const Color(0xFF496B5D)),
      ),
      child: const Row(
        children: [
          Icon(Icons.nights_stay_outlined, color: _gold, size: 34),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ألا بذكر الله تطمئن القلوب',
                  style: TextStyle(
                    color: Color(0xFFF5EBD2),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'اضغط على مساحة الذكر لزيادة عدّاده',
                  style: TextStyle(color: Color(0xFFB8CBBF), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dhikrCard(Dhikr dhikr) {
    final progress = dhikr.target > 0
        ? (dhikr.count / dhikr.target).clamp(0.0, 1.0)
        : 0.0;
    final completed = dhikr.target > 0 && dhikr.count >= dhikr.target;

    return Material(
      color: _card,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // الضغط على أي مكان في البطاقة يزيد هذا الذكر وحده.
        // قائمة الخيارات منفصلة حتى لا تنفذ زيادة العداد عند استخدامها.
        onTap: () => _increment(dhikr),
        splashColor: _gold.withValues(alpha: 0.12),
        highlightColor: _gold.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      dhikr.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFF5EBD2),
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 145),
                    icon: const Icon(
                      Icons.more_vert,
                      color: Color(0xFFB8CBBF),
                      size: 20,
                    ),
                    color: const Color(0xFF244B3E),
                    onSelected: (value) {
                      if (value == 'edit') _editDhikr(dhikr: dhikr);
                      if (value == 'reset') _reset(dhikr);
                      if (value == 'delete') _deleteDhikr(dhikr);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('تعديل الذكر'),
                      ),
                      PopupMenuItem(
                        value: 'reset',
                        child: Text('تصفير العداد'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('حذف الذكر'),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Text(
                  '${dhikr.count}',
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 38,
                    height: 1.1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  dhikr.target > 0 ? 'من ${dhikr.target}' : 'مرة',
                  style: const TextStyle(
                    color: Color(0xFFB8CBBF),
                    fontSize: 12,
                  ),
                ),
              ),
              if (dhikr.target > 0) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: const Color(0xFF34584B),
                    valueColor: const AlwaysStoppedAnimation<Color>(_gold),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    completed ? Icons.check_circle : Icons.touch_app,
                    color: completed
                        ? const Color(0xFF9AC9A5)
                        : _gold,
                    size: 16,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      completed ? 'اكتمل الهدف' : 'اضغط للزيادة +1',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFB8CBBF),
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.spa_outlined, color: _gold, size: 54),
            const SizedBox(height: 14),
            const Text(
              'لا توجد أذكار حالياً',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _editDhikr(),
              icon: const Icon(Icons.add),
              label: const Text('إضافة أول ذكر'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DhikrFormResult {
  const _DhikrFormResult({required this.name, required this.target});
  final String name;
  final int target;
}
