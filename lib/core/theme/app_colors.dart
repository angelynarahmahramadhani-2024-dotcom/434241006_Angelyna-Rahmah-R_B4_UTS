import 'package:flutter/material.dart';

class AppColors {
  // ── Primary Palette ──
  static const Color primary = Color(0xFF4F46E5);       // Indigo 600
  static const Color primaryLight = Color(0xFF818CF8);   // Indigo 400
  static const Color primaryDark = Color(0xFF3730A3);    // Indigo 800

  // ── Accent ──
  static const Color accent = Color(0xFF14B8A6);         // Teal 500
  static const Color accentLight = Color(0xFF5EEAD4);    // Teal 300

  // ── Status Colors ──
  static const Color open = Color(0xFF3B82F6);           // Blue 500
  static const Color assigned = Color(0xFF8B5CF6);       // Violet 500
  static const Color inProgress = Color(0xFFF59E0B);     // Amber 500
  static const Color closed = Color(0xFF6B7280);         // Gray 500
  static const Color critical = Color(0xFFEF4444);       // Red 500
  static const Color resolved = Color(0xFF10B981);       // Emerald 500 (dipakai sebagai warna sukses)

  // ── Priority Colors ──
  static const Color priorityLow = Color(0xFF6EE7B7);
  static const Color priorityMedium = Color(0xFFFCD34D);
  static const Color priorityHigh = Color(0xFFFB923C);
  static const Color priorityCritical = Color(0xFFF87171);

  // ── Light Theme ──
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightDivider = Color(0xFFF1F5F9);

  // ── Dark Theme ──
  static const Color darkBg = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF1E293B);

  // ── Gradient ──
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF7C3AED)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, Color(0xFF06B6D4)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
  );

  static Color getStatusColor(String status) {
    switch (status) {
      case 'open':
        return open;
      case 'assigned':
        return assigned;
      case 'in_progress':
        return inProgress;
      case 'closed':
        return closed;
      default:
        return closed;
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority) {
      case 'low':
        return priorityLow;
      case 'medium':
        return priorityMedium;
      case 'high':
        return priorityHigh;
      case 'critical':
        return priorityCritical;
      default:
        return priorityMedium;
    }
  }
}
