import 'package:flutter/material.dart';

/// Fragrance / Scent model for laundry orders.
class LaundryFragrance {
  final String id;
  final String name;
  final String description;
  final String category; // 'baju', 'sepatu', 'karpet'
  final IconData icon;

  const LaundryFragrance({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.icon = Icons.air_rounded,
  });
}

/// Treatment / Finishing package model with distinct prices based on
/// whether ironing (setrika) and neat folding/finishing (dirapikan) are included.
class LaundryTreatmentPackage {
  final String id;
  final String title;
  final String subtitle;
  final int pricePerUnit;
  final bool hasIroning;
  final bool hasNeatFolding;
  final IconData icon;

  const LaundryTreatmentPackage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.pricePerUnit,
    required this.hasIroning,
    required this.hasNeatFolding,
    this.icon = Icons.check_circle_outline_rounded,
  });
}

/// Returns the fragrance options tailored for the given service.
List<LaundryFragrance> getFragrancesForService(String serviceId) {
  if (serviceId == 'sepatu') {
    return const [
      LaundryFragrance(
        id: 'bubble_gum_apel',
        name: 'Bubble Gum & Apel',
        description: 'Aroma manis ceria permen karet & buah apel segar untuk sepatu',
        category: 'sepatu',
        icon: Icons.bubble_chart_rounded,
      ),
      LaundryFragrance(
        id: 'flap_shoes',
        name: 'Flap Shoes',
        description: 'Formula khusus material sepatu kanvas, sneakers & knit',
        category: 'sepatu',
        icon: Icons.roller_skating_rounded,
      ),
      LaundryFragrance(
        id: 'spotless_shoe_care',
        name: 'Spotless Shoe Care',
        description: 'Perlindungan anti-bakteri higienis & aroma bersih sporty',
        category: 'sepatu',
        icon: Icons.verified_rounded,
      ),
    ];
  }

  if (serviceId == 'karpet') {
    return const [
      LaundryFragrance(
        id: 'spotless_shoe',
        name: 'Spotless Shoe',
        description: 'Formula higienis deep clean serat karpet tebal & permadani',
        category: 'karpet',
        icon: Icons.layers_rounded,
      ),
      LaundryFragrance(
        id: 'apple_lemon_fresh',
        name: 'Apple / Lemon Fresh',
        description: 'Aroma sitrus buah apel & lemon penetral bau apek karpet',
        category: 'karpet',
        icon: Icons.eco_rounded,
      ),
    ];
  }

  // Default: Pakaian / Baju (kiloan, satuan, express, selimut)
  return const [
    LaundryFragrance(
      id: 'snappy_philux',
      name: 'Snappy & Philux',
      description: 'Kombinasi klasik segar floral favorit laundry, harum tahan lama',
      category: 'baju',
      icon: Icons.spa_rounded,
    ),
    LaundryFragrance(
      id: 'akasia_sakura',
      name: 'Akasia & Sakura',
      description: 'Aroma manis lembut kelopak bunga sakura & akasia elegan',
      category: 'baju',
      icon: Icons.local_florist_rounded,
    ),
    LaundryFragrance(
      id: 'ocean_aqua_fresh',
      name: 'Ocean Fresh / Aqua Fresh',
      description: 'Sensasi wangi sejuk angin laut menyegarkan & bebas apek',
      category: 'baju',
      icon: Icons.water_drop_rounded,
    ),
    LaundryFragrance(
      id: 'downy_red_mystique',
      name: 'Downy (Red/Mystique)',
      description: 'Aroma mewah floral oriental premium pelembut konsentrat',
      category: 'baju',
      icon: Icons.auto_awesome_rounded,
    ),
  ];
}

/// Returns the finishing / treatment packages with distinct prices for each service.
List<LaundryTreatmentPackage> getTreatmentPackagesForService(String serviceId) {
  switch (serviceId) {
    case 'kiloan':
      return const [
        LaundryTreatmentPackage(
          id: 'cuci_setrika_rapi',
          title: 'Cuci + Setrika + Rapikan (Komplit)',
          subtitle: 'Cuci bersih, setrika uap rapi, dan dilipat rapi anti kusut',
          pricePerUnit: 7000,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.iron_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'cuci_rapikan_tanpa_setrika',
          title: 'Cuci + Rapikan (Tanpa Setrika)',
          subtitle: 'Dicuci & dikeringkan mesin, dilipat rapi tanpa disetrika',
          pricePerUnit: 5000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.inventory_2_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'cuci_saja_tanpa_setrika_rapi',
          title: 'Cuci Saja (Tanpa Setrika & Rapikan)',
          subtitle: 'Hanya dicuci dan dikeringkan, dikemas langsung tanpa lipat',
          pricePerUnit: 4000,
          hasIroning: false,
          hasNeatFolding: false,
          icon: Icons.local_laundry_service_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'setrika_rapikan_saja',
          title: 'Setrika + Rapikan Saja (Tanpa Cuci)',
          subtitle: 'Pakaian bersih dari rumah, hanya disetrika uap & dilipat rapi',
          pricePerUnit: 4500,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.dry_cleaning_rounded,
        ),
      ];

    case 'express':
      return const [
        LaundryTreatmentPackage(
          id: 'express_cuci_setrika_rapi',
          title: 'Cuci + Setrika + Rapikan Express (Komplit)',
          subtitle: 'Prioritas kilat 6-12 jam, setrika uap rapi & kemasan eksklusif',
          pricePerUnit: 12000,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.bolt_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'express_cuci_rapikan_tanpa_setrika',
          title: 'Cuci + Rapikan Express (Tanpa Setrika)',
          subtitle: 'Kilat 6-12 jam cuci kering & dilipat rapi tanpa disetrika',
          pricePerUnit: 9000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.inventory_2_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'express_cuci_saja_tanpa_setrika_rapi',
          title: 'Cuci Saja Express (Tanpa Setrika & Rapikan)',
          subtitle: 'Kilat 6-12 jam cuci kering langsung kemas tanpa setrika & lipat',
          pricePerUnit: 7500,
          hasIroning: false,
          hasNeatFolding: false,
          icon: Icons.local_laundry_service_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'express_setrika_rapikan_saja',
          title: 'Setrika + Rapikan Express Saja',
          subtitle: 'Kilat 6-12 jam setrika uap cepat & pelipatan rapi',
          pricePerUnit: 8000,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.dry_cleaning_rounded,
        ),
      ];

    case 'satuan':
      return const [
        LaundryTreatmentPackage(
          id: 'satuan_cuci_setrika_rapi',
          title: 'Cuci + Setrika + Rapikan (Komplit)',
          subtitle: 'Pembersihan manual per helai, setrika uap, gantung & plastik pelindung',
          pricePerUnit: 15000,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.iron_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'satuan_cuci_rapikan_tanpa_setrika',
          title: 'Cuci + Rapikan (Tanpa Setrika)',
          subtitle: 'Pembersihan detail per helai & dilipat/gantung rapi tanpa setrika',
          pricePerUnit: 12000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.inventory_2_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'satuan_cuci_saja_tanpa_setrika_rapi',
          title: 'Cuci Saja (Tanpa Setrika & Rapikan)',
          subtitle: 'Hanya pencucian detail per helai tanpa setrika & tanpa perapian',
          pricePerUnit: 10000,
          hasIroning: false,
          hasNeatFolding: false,
          icon: Icons.local_laundry_service_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'satuan_setrika_rapikan_saja',
          title: 'Setrika Uap & Rapikan Saja (Tanpa Cuci)',
          subtitle: 'Hanya setrika uap presisi & gantung rapi untuk pakaian bersih',
          pricePerUnit: 8000,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.dry_cleaning_rounded,
        ),
      ];

    case 'sepatu':
      return const [
        LaundryTreatmentPackage(
          id: 'sepatu_deep_clean_semir_rapi',
          title: 'Deep Clean + Semir & Rapikan (Komplit)',
          subtitle: 'Cuci menyeluruh luar dalam, unyellowing, semir kilap & rapikan tali/insole',
          pricePerUnit: 25000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.roller_skating_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'sepatu_cuci_rapikan_tanpa_semir',
          title: 'Cuci Bersih + Rapikan (Tanpa Semir/Detailing)',
          subtitle: 'Cuci bagian luar-dalam & pasang tali rapi tanpa semir/unyellowing',
          pricePerUnit: 21000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.inventory_2_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'sepatu_fast_clean_cuci_saja',
          title: 'Fast Clean / Cuci Saja (Tanpa Semir & Rapikan)',
          subtitle: 'Pembersihan cepat upper & midsole tanpa semir & perapian tali',
          pricePerUnit: 17000,
          hasIroning: false,
          hasNeatFolding: false,
          icon: Icons.cleaning_services_rounded,
        ),
      ];

    case 'karpet':
      return const [
        LaundryTreatmentPackage(
          id: 'karpet_cuci_basah_vakum_rapi',
          title: 'Cuci Basah + Vakum + Rapikan Gulung (Komplit)',
          subtitle: 'Pencucian hidrolik, sedot tungau, rapikan serat bulu & gulung plastik',
          pricePerUnit: 35000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.layers_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'karpet_cuci_rapikan_tanpa_vakum',
          title: 'Cuci Basah + Rapikan (Tanpa Vakum Tungau)',
          subtitle: 'Cuci bilas bersih dan gulung rapi tanpa proses vakum tungau khusus',
          pricePerUnit: 28000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.inventory_2_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'karpet_vakum_saja_tanpa_cuci_basah',
          title: 'Vakum & Bersih Debu Saja (Tanpa Cuci Basah & Rapikan)',
          subtitle: 'Dry vacuum intensif penghilang tungau & debu tanpa cuci air & gulung',
          pricePerUnit: 20000,
          hasIroning: false,
          hasNeatFolding: false,
          icon: Icons.air_rounded,
        ),
      ];

    case 'selimut':
      return const [
        LaundryTreatmentPackage(
          id: 'selimut_cuci_setrika_rapi',
          title: 'Cuci + Setrika + Rapikan Bedding (Komplit)',
          subtitle: 'Kapasitas besar, pelembut ekstra, disetrika uap & dilipat rapi',
          pricePerUnit: 20000,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.bed_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'selimut_cuci_rapikan_tanpa_setrika',
          title: 'Cuci + Rapikan Lipat (Tanpa Setrika)',
          subtitle: 'Cuci kering mesin & dilipat rapi dalam kemasan tanpa setrika uap',
          pricePerUnit: 17000,
          hasIroning: false,
          hasNeatFolding: true,
          icon: Icons.inventory_2_rounded,
        ),
        LaundryTreatmentPackage(
          id: 'selimut_cuci_kering_saja_tanpa_setrika',
          title: 'Cuci + Kering Saja (Tanpa Setrika & Rapikan)',
          subtitle: 'Cuci bersih dan kering mesin standar tanpa setrika & lipat khusus',
          pricePerUnit: 14000,
          hasIroning: false,
          hasNeatFolding: false,
          icon: Icons.local_laundry_service_rounded,
        ),
      ];

    default:
      return [
        LaundryTreatmentPackage(
          id: 'default_komplit',
          title: 'Layanan Komplit (Cuci + Setrika + Rapikan)',
          subtitle: 'Layanan cuci, setrika, dan perapian standar',
          pricePerUnit: 7000,
          hasIroning: true,
          hasNeatFolding: true,
          icon: Icons.check_circle_outline_rounded,
        ),
      ];
  }
}
