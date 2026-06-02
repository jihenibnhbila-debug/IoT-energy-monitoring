import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/energy_viewmodel.dart';
import '../../models/site.dart';

class SiteSelector extends StatefulWidget {
  const SiteSelector({super.key});

  @override
  State<SiteSelector> createState() => _SiteSelectorState();
}

class _SiteSelectorState extends State<SiteSelector> {

  final List<Site> demoSites = [
    Site(
      id: '1',
      name: 'Maison (domestique)',
      type: SiteType.home,
      location: '',
    ),
    Site(
      id: '2',
      name: 'Industry',
      type: SiteType.industry,
      location: '',
    ),
    Site(
      id: '3',
      name: 'Agriculture',
      type: SiteType.agriculture,
      location: '',
    ),
  ];

  @override
  void initState() {
    super.initState();

    // 🔥 load config au démarrage
    Future.microtask(() {
      Provider.of<EnergyViewModel>(context, listen: false)
          .loadUserConfig(demoSites);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<EnergyViewModel>(context);

    final Site selectedSite =
        viewModel.selectedSite ?? demoSites.first;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Site>(
          value: selectedSite,
          isExpanded: true,
          icon: const Icon(Icons.place, color: Colors.blue),
          onChanged: (Site? newSite) {
            if (newSite != null) {
              viewModel.selectSite(newSite);
            }
          },
          items: demoSites.map((site) {
            return DropdownMenuItem<Site>(
              value: site,
              child: Row(
                children: [
                  Icon(
                    _getIconForType(site.type),
                    size: 20,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    site.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  IconData _getIconForType(SiteType type) {
    switch (type) {
      case SiteType.home:
        return Icons.home;
      case SiteType.industry:
        return Icons.factory;
      case SiteType.agriculture:
        return Icons.agriculture;
    }
  }
}