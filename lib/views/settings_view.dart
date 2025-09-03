// lib/views/settings_view.dart
import 'package:flutter/material.dart';
import 'package:vortex/utils/settings_manager.dart';
import 'package:vortex/widgets/app_drawer.dart';


class SettingsView extends StatefulWidget {
  const SettingsView({Key? key}) : super(key: key);
  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _showHidden = false;

  @override
  void initState() {
    super.initState();
    _loadSetting();
  }

  Future<void> _loadSetting() async {
    final bool current = await SettingsManager.getShowHidden();
    setState(() => _showHidden = current);
  }

  Future<void> _onToggle(bool value) async {
    await SettingsManager.setShowHidden(value);
    setState(() => _showHidden = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Show hidden files & folders'),
            subtitle: const Text('If disabled, any item whose name starts with “.” will be hidden.'),
            value: _showHidden,
            onChanged: _onToggle,
            secondary: const Icon(Icons.visibility),
          ),
        ],
      ),
    );
  }
}
