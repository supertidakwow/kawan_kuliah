import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/content_provider.dart';
import '../../providers/courses_provider.dart';
import '../../theme.dart';
import '../../widgets/avatars/avatar_circle.dart';
import '../../widgets/buttons/outline_button.dart';
import '../../widgets/cards/card_box.dart';
import '../../widgets/cards/surface_card.dart';
import '../../widgets/charts/simple_bar_chart.dart';
import '../../widgets/labels/info_label.dart';
import '../../widgets/labels/pill_tag.dart';
import '../../widgets/labels/section_title.dart';
import '../../widgets/navigation/tab_pill.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final user = ref.watch(authProvider).user;

    return Column(
      children: [
        Container(
          color: p.headerBg,
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 0),
                child: Row(
                  children: [
                    Image.asset('assets/images/logo.png', width: 28, height: 28),
                    const SizedBox(width: 8),
                    Text(
                      'KawanKuliah',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: p.textPrimary),
                    ),
                    const Spacer(),
                    _BellButton(onTap: () => context.push('/notifications')),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    AvatarCircle(size: 58, showPhoto: user.hasPhoto),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Welcome, ${user.name.split(' ').take(2).join(' ')}',
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: p.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      TabPill(
                        label: const ['Jadwal', 'Statistik', 'Peringkat'][i],
                        selected: _tab == i,
                        onTap: () => setState(() => _tab = i),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _tab,
            children: const [
              _JadwalTab(),
              _StatistikTab(),
              _PeringkatTab(),
            ],
          ),
        ),
      ],
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
        child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 22),
      ),
    );
  }
}

class _JadwalTab extends ConsumerWidget {
  const _JadwalTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final courses = ref.watch(coursesProvider);
    if (courses.isEmpty) {
      return Center(
        child: Text('Belum ada mata kuliah.', style: TextStyle(color: p.textMuted)),
      );
    }
    final course = courses.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 110),
      children: [
        const SectionTitle('Jadwal Kuliah Hari Ini'),
        const SizedBox(height: 14),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      course.name,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: p.textPrimary),
                    ),
                  ),
                  Text(
                    '${course.sks} SKS',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const InfoLabel('Hari dan Jam'),
              const SizedBox(height: 2),
              Text(course.schedule, style: TextStyle(fontSize: 14, color: p.textBody)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const InfoLabel('Dosen'),
                        const SizedBox(height: 2),
                        Text(course.lecturer, style: TextStyle(fontSize: 14, color: p.textBody)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const InfoLabel('Kelas'),
                        const SizedBox(height: 2),
                        Text(course.classRoom, style: TextStyle(fontSize: 14, color: p.textBody)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OutlineButton(
                label: 'Detail',
                height: 40,
                onPressed: () => context.push('/courses/${course.id}'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionTitle('Timeline Perkuliahan'),
        const SizedBox(height: 14),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calendar_month_outlined, color: p.primaryStrong, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Pemrograman Web', style: context.txt.titleMedium)),
                ],
              ),
              const SizedBox(height: 16),
              const _TimelineItem(week: 8, title: 'Ujian Tengah Semester'),
              Divider(height: 24, color: p.border),
              const _TimelineItem(week: 12, title: 'Kuis'),
              Divider(height: 24, color: p.border),
              const _TimelineItem(week: 16, title: 'Ujian Akhir Semester'),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.week, required this.title});

  final int week;
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 62),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text('Minggu', style: TextStyle(fontSize: 11, color: p.textBody)),
                Text('$week', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: p.textPrimary)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: context.txt.titleSmall)),
        ],
      ),
    );
  }
}

class _StatistikTab extends StatefulWidget {
  const _StatistikTab();

  @override
  State<_StatistikTab> createState() => _StatistikTabState();
}

class _StatistikTabState extends State<_StatistikTab> {
  static const _months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni'];
  int _month = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 110),
      children: [
        const SectionTitle('Statistik Belajar'),
        const SizedBox(height: 14),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Grafik Pemahaman',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.textPrimary),
                    ),
                  ),
                  Text('Data contoh', style: TextStyle(fontSize: 12, color: p.primaryStrong)),
                ],
              ),
              const SizedBox(height: 18),
              SimpleBarChart(
                values: const [75],
                labels: const ['Pemrograman Web'],
                maxValue: 100,
                height: 96,
                showValue: true,
                valueSuffix: '%',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Grafik Keaktifan Belajar',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.textPrimary),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _month = (_month + 1) % _months.length),
                    child: PillTag(text: _months[_month]),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SimpleBarChart(
                values: const [5, 4, 7, 3],
                labels: const ['Minggu 1', 'Minggu 2', 'Minggu 3', 'Minggu 4'],
                maxValue: 8,
                height: 110,
                showValue: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PeringkatTab extends ConsumerStatefulWidget {
  const _PeringkatTab();

  @override
  ConsumerState<_PeringkatTab> createState() => _PeringkatTabState();
}

class _PeringkatTabState extends ConsumerState<_PeringkatTab> {
  static const _scopes = ['Global', 'Universitas', 'Fakultas', 'Prodi'];
  static const _scopeKeys = ['global', 'university', 'faculty', 'major'];
  int _scope = 0;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final user = ref.watch(authProvider).user;
    final entries = ref.watch(leaderboardProvider(_scopeKeys[_scope]));

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
      children: [
        GestureDetector(
          onTap: () => setState(() => _open = !_open),
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: p.cardBg, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Text(
                  _open ? 'Pilih cakupan peringkat' : _scopes[_scope],
                  style: TextStyle(fontSize: 13, color: _open ? p.textMuted : p.primaryStrong),
                ),
                const Spacer(),
                Icon(_open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: p.textMuted),
              ],
            ),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: 6),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < _scopes.length; i++)
                  InkWell(
                    onTap: () => setState(() {
                      _scope = i;
                      _open = false;
                    }),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: i == _scope ? p.cardAlt : Colors.transparent,
                        border: i == _scopes.length - 1 ? null : Border(bottom: BorderSide(color: p.border)),
                      ),
                      child: Text(
                        _scopes[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: i == _scope ? FontWeight.w600 : FontWeight.w400,
                          color: i == _scope ? p.primaryStrong : p.textBody,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Peringkat ${_scopes[_scope]}',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: p.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                'Peringkat mahasiswa berdasarkan jumlah poin',
                style: TextStyle(fontSize: 11, color: p.textMuted),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < entries.length; i++)
                _RankRow(rank: i + 1, entry: entries[i], showDivider: i != entries.length - 1),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CardBox(
          radius: 12,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Posisi Anda', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.textPrimary)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(8)),
                    child: Text('Belum Masuk Peringkat', style: TextStyle(fontSize: 9, color: p.primaryStrong)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('${user.faculty} · ${user.major}', style: TextStyle(fontSize: 11, color: p.textMuted)),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    user.points.toString(),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.primaryStrong),
                  ),
                  const SizedBox(width: 4),
                  Text('poin', style: TextStyle(fontSize: 12, color: p.primaryStrong)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.entry, required this.showDivider});

  final int rank;
  final LeaderboardEntry entry;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isTop = rank <= 3;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: showDivider ? Border(bottom: BorderSide(color: p.border)) : null,
      ),
      child: Row(
        children: [
          if (isTop)
            Icon(
              Icons.workspace_premium_rounded,
              size: 22,
              color: const [Color(0xFFF59E0B), Color(0xFFCBD5E1), Color(0xFFD97706)][rank - 1],
            )
          else
            Container(
              width: 22,
              alignment: Alignment.center,
              child: Text(rank.toString(), style: TextStyle(fontSize: 12, color: p.textMuted)),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.textPrimary)),
                const SizedBox(height: 1),
                Text(entry.faculty, style: TextStyle(fontSize: 10, color: p.textMuted)),
              ],
            ),
          ),
          PillTag(text: entry.points.toString()),
        ],
      ),
    );
  }
}
