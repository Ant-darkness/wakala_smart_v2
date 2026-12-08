import 'package:flutter/material.dart';

import '../../application/registers_controller.dart';
import '../../domain/entities/daily_register.dart';
import '../widgets/register_summary_cards.dart';
import '../widgets/register_tile.dart';

class RegistersPage extends StatefulWidget {
  const RegistersPage({
    super.key,
    required this.controller,
    this.onOpenRegister,
    this.onRegisterTap,
  });

  final RegistersController controller;
  final VoidCallback? onOpenRegister;
  final ValueChanged<DailyRegister>? onRegisterTap;

  @override
  State<RegistersPage> createState() => _RegistersPageState();
}

class _RegistersPageState extends State<RegistersPage> {
  @override
  void initState() {
    super.initState();
    _loadRegisters();
  }

  Future<void> _loadRegisters() async {
    try {
      await widget.controller.loadRegisters();

      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() {});
    }
  }

  Future<void> _refresh() async {
    await _loadRegisters();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Registers'),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onOpenRegister,
        icon: const Icon(Icons.add),
        label: const Text('Open register'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            RegisterSummaryCards(
              openCount: controller.openRegisterCount,
              closedCount: controller.closedRegisterCount,
            ),
            const SizedBox(height: 20),
            Text(
              'Register history',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<DailyRegister>>(
              stream: controller.watchRegisters(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _MessageView(
                    message: 'Failed to load registers.',
                    icon: Icons.error_outline,
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final registers = snapshot.data ?? [];

                if (registers.isEmpty) {
                  return const _MessageView(
                    message: 'No registers have been created yet.',
                    icon: Icons.receipt_long_outlined,
                  );
                }

                return Column(
                  children: registers
                      .map(
                        (register) => RegisterTile(
                          register: register,
                          onTap: widget.onRegisterTap == null
                              ? null
                              : () => widget.onRegisterTap!(register),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.message, required this.icon});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 42),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
