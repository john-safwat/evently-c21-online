import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String nameEn;
  final String nameAr;
  final IconData icon;
  final String lightImage;
  final String darkImage;

  const CategoryModel({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.icon,
    required this.lightImage,
    required this.darkImage,
  });

  String getImage(bool isDark) => isDark ? darkImage : lightImage;

  String getLocalizedName(BuildContext context) {
    final l10n = context.localizations;
    switch (id) {
      case 'all':
        return l10n.all;
      case 'sport':
        return l10n.sport;
      case 'birthday':
        return l10n.birthday;
      case 'meeting':
        return l10n.meeting;
      case 'exhibition':
        return l10n.exhibition;
      case 'book_club':
        return l10n.bookClub;
      default:
        return nameEn;
    }
  }

  static const CategoryModel allCategory = CategoryModel(
    id: 'all',
    nameEn: 'All',
    nameAr: 'الكل',
    icon: Icons.grid_view_rounded,
    lightImage: '',
    darkImage: '',
  );

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'book_club',
      nameEn: 'Book club',
      nameAr: 'نادي الكتاب',
      icon: Icons.menu_book_outlined,
      lightImage: 'assets/images/Book Club Light.png',
      darkImage: 'assets/images/Book Club Dark.png',
    ),
    CategoryModel(
      id: 'sport',
      nameEn: 'Sport',
      nameAr: 'رياضة',
      icon: Icons.directions_bike_outlined,
      lightImage: 'assets/images/Sport Light.png',
      darkImage: 'assets/images/Sport Dark.png',
    ),
    CategoryModel(
      id: 'birthday',
      nameEn: 'Birthday',
      nameAr: 'عيد ميلاد',
      icon: Icons.cake_outlined,
      lightImage: 'assets/images/Birthday Light.png',
      darkImage: 'assets/images/Birthday Dark.png',
    ),
    CategoryModel(
      id: 'meeting',
      nameEn: 'Meeting',
      nameAr: 'اجتماع',
      icon: Icons.business_center_outlined,
      lightImage: 'assets/images/Meeting Light.png',
      darkImage: 'assets/images/Meeting Dark.png',
    ),
    CategoryModel(
      id: 'exhibition',
      nameEn: 'Exhibition',
      nameAr: 'معرض',
      icon: Icons.palette_outlined,
      lightImage: 'assets/images/Exhibition Light.png',
      darkImage: 'assets/images/Exhibition Dark.png',
    ),
  ];

  static List<CategoryModel> get homeCategories => [
    allCategory,
    categories[1], // Sport
    categories[2], // Birthday
    categories[3], // Meeting
    categories[4], // Exhibition
    categories[0], // Book club
  ];

  static CategoryModel getById(String? id) {
    return categories.firstWhere(
      (category) => category.id == id,
      orElse: () => categories.first,
    );
  }
}
