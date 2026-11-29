import 'package:flutter/material.dart';

import '../../../../core/app_fonts.dart';
import '../../../../core/app_theme.dart';
import 'header_section.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;
  final String hintText;
  final bool showFilterButton;

  const SearchBarWidget({
    super.key,
    this.controller,
    this.onChanged,
    this.onFilterTap,
    this.hintText = 'Cari posisi atau perusahaan...',
    this.showFilterButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFC9CDD8), width: 1.0),
            ),
            child: Row(
              children: [
                const SizedBox(width: 15),
                const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF6B7280),
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    style: AppFonts.inter(
                      fontSize: 11.5,
                      color: AppColors.textDark,
                    ),
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: AppFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF7A7F8C),
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
        ),
        if (showFilterButton) ...[
          const SizedBox(width: 12),
          SoftWhiteCircleButton(
            size: 48,
            onTap: onFilterTap,
            child: const Icon(
              Icons.tune_rounded,
              color: Color(0xFF0A2090),
              size: 22,
            ),
          ),
        ],
      ],
    );
  }
}

