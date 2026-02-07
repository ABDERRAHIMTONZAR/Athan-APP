import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/app_header.dart';
import '../widgets/settings_section_title.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_switch_tile.dart';
import '../widgets/settings_arrow_tile.dart';
import '../theme/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool prayerNotif = true;
  bool adhanSound = true;
  bool vibration = true;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: AppHeader(
              title: "Réglages",
              subtitle: "Personnalisez votre expérience",
              icon: Icons.settings,
              onBack: null,
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),

          const SliverToBoxAdapter(
            child: SettingsSectionTitle(title: "GÉNÉRAL"),
          ),

          SliverToBoxAdapter(
            child: SettingsCard(
              children: [
                // 🌙 MODE SOMBRE GLOBAL
                SettingsSwitchTile(
                  icon: Icons.dark_mode,
                  color: Colors.indigo,
                  title: "Mode sombre",
                  subtitle: "Activer le thème sombre",
                  value: theme.isDark,
                  onChanged: (v) =>
                      context.read<ThemeController>().toggle(v),
                ),

                SettingsSwitchTile(
                  icon: Icons.notifications,
                  color: Colors.blue,
                  title: "Notifications de prière",
                  subtitle: "Recevoir les notifications",
                  value: prayerNotif,
                  onChanged: (v) =>
                      setState(() => prayerNotif = v),
                ),

                SettingsSwitchTile(
                  icon: Icons.volume_up,
                  color: Colors.purple,
                  title: "Son de l'Adhan",
                  subtitle: "Jouer l'adhan",
                  value: adhanSound,
                  onChanged: (v) =>
                      setState(() => adhanSound = v),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 24),
          ),

          const SliverToBoxAdapter(
            child: SettingsSectionTitle(title: "PRÉFÉRENCES"),
          ),

          SliverToBoxAdapter(
            child: SettingsCard(
              children: [
                SettingsArrowTile(
                  icon: Icons.language,
                  color: Colors.green,
                  title: "Langue",
                  subtitle: "Français",
                  onTap: () {},
                ),
                SettingsArrowTile(
                  icon: Icons.calculate,
                  color: Colors.orange,
                  title: "Méthode de calcul",
                  subtitle: "Ligue Islamique Mondiale",
                  onTap: () {},
                ),
                SettingsArrowTile(
                  icon: Icons.info_outline,
                  color: Colors.grey,
                  title: "À propos",
                  subtitle: "Version 1.0.0",
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 40),
          ),
        ],
      ),
    );
  }
}
