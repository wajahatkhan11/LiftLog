import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';
import 'body_progress_screen.dart';
import 'personal_records_screen.dart';

class ProgressHubScreen extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const ProgressHubScreen({super.key, this.onOpenDrawer});

  @override
  State<ProgressHubScreen> createState() => _ProgressHubScreenState();
}

class _ProgressHubScreenState extends State<ProgressHubScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        leading: widget.onOpenDrawer != null
            ? IconButton(
                tooltip: "Open Menu",
                icon: const Icon(Icons.menu_rounded),
                onPressed: widget.onOpenDrawer,
              )
            : null,
        title: const Text("Progress"),
        actions: const [ThemeToggleButton()],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.ink(context),
          unselectedLabelColor: AppTheme.inkMuted(context),
          indicatorColor: AppTheme.primaryLime,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: "Body Progress"),
            Tab(text: "Personal Records"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          BodyProgressScreen(),
          PersonalRecordsScreen(),
        ],
      ),
    );
  }
}
