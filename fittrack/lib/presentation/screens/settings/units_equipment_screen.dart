import 'package:flutter/material.dart';

import '../../widgets/ambient_mesh_background.dart';
import 'units_equipment/widgets/gym_profile_section.dart';
import 'units_equipment/widgets/hardware_defaults_card.dart';
import 'units_equipment/widgets/measurements_section.dart';
import 'units_equipment/widgets/units_header.dart';

/// Units & Equipment Settings screen rebuilt with FitTrack's dynamic theming,
/// frosted glass surfaces, and Category A modular header.
class UnitsEquipmentScreen extends StatelessWidget {
  const UnitsEquipmentScreen({super.key});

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
                          UnitsHeader(),
                          SizedBox(height: 4),
                          MeasurementsSection(),
                          SizedBox(height: 20),
                          HardwareDefaultsCard(),
                          SizedBox(height: 20),
                          GymProfileSection(),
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
