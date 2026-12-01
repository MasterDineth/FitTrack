import 'package:flutter/material.dart';

import '../../widgets/ambient_mesh_background.dart';
import 'workout_preferences/widgets/audio_haptics_section.dart';
import 'workout_preferences/widgets/timers_workflow_section.dart';
import 'workout_preferences/widgets/tracking_progression_section.dart';
import 'workout_preferences/widgets/workout_prefs_header.dart';
import 'workout_preferences/widgets/workout_prefs_reset_bar.dart';

/// Workout Preferences Settings screen rebuilt with FitTrack's dynamic theming,
/// frosted glass cards, and Category A modular header.
class WorkoutPreferencesScreen extends StatelessWidget {
  const WorkoutPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 24.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientMeshBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverSafeArea(
                  top: true,
                  bottom: false,
                  sliver: SliverPadding(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 4,
                      bottom: bottomPadding,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate.fixed(
                        const [
                          WorkoutPrefsHeader(),
                          SizedBox(height: 4),
                          TimersWorkflowSection(),
                          TrackingProgressionSection(),
                          AudioHapticsSection(),
                          WorkoutPrefsResetBar(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
