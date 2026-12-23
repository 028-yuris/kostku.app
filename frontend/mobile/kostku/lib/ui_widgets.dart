import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'api.dart';

// ============================================================================
// WARNA & TEMA (tetap memakai palet KostKu: teal + oranye + krem)
// ============================================================================
const Color kBrand = Color(0xFF176B78);
const Color kBrandDark = Color(0xFF0F5560);
const Color kBrandLight = Color(0xFF2A97A5);
const Color kAccent = Color(0xFFF47B20);
const Color kCream = Color(0xFFFDF3E9);

const Color kInk = Color(0xFF1F2937);
const Color kMuted = Color(0xFF6B7280);
const Color kLine = Color(0xFFEFE5D8);
const Color kSuccess = Color(0xFF059669);
const Color kDanger = Color(0xFFDC2626);

ThemeData buildKostkuTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kBrand,
    primary: kBrand,
    secondary: kAccent,
    surface: Colors.white,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kCream,
    visualDensity: VisualDensity.standard,
  );
  const radius14 = BorderRadius.all(Radius.circular(14));

  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: kInk, displayColor: kInk),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Color(0x22000000),
      centerTitle: false,
      titleTextStyle: TextStyle(color: kInk, fontSize: 18, fontWeight: FontWeight.w800),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: kAccent.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kBrand,
        side: const BorderSide(color: kBrand, width: 1.2),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: kBrand,
        minimumSize: const Size(48, 44),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      labelStyle: const TextStyle(color: kMuted, fontSize: 14.5),
      floatingLabelStyle: const TextStyle(color: kBrand, fontWeight: FontWeight.w600),
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 14.5),
      prefixIconColor: kMuted,
      suffixIconColor: kMuted,
      border: OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: const OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: kBrand, width: 1.6)),
      errorBorder: OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: Colors.red.shade400)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: radius14, borderSide: BorderSide(color: Colors.red.shade600, width: 1.6)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      elevation: 8,
      shadowColor: Colors.black26,
      indicatorColor: kBrand.withValues(alpha: 0.14),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((s) {
        final sel = s.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
          color: sel ? kBrand : kMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((s) {
        final sel = s.contains(WidgetState.selected);
        return IconThemeData(size: 24, color: sel ? kBrand : kMuted);
      }),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kInk,
      contentTextStyle: const TextStyle(fontSize: 14, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kInk),
      contentTextStyle: const TextStyle(fontSize: 14.5, color: kMuted, height: 1.4),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kAccent,
      foregroundColor: Colors.white,
      elevation: 3,
      extendedTextStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontSize: 14.5, color: kInk),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: kBrand),
    dividerTheme: const DividerThemeData(color: kLine, thickness: 1, space: 1),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        visualDensity: VisualDensity.standard,
        textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? kBrand : Colors.white,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : kInk,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : kBrand,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: kBrand.withValues(alpha: 0.35))),
      ),
    ),
  );
}

// ============================================================================
// HELPER UMUM
// ============================================================================

/// Pesan error yang ramah pengguna.
String pesanGalat(Object e) {
  final s = e.toString();
  if (s.contains('SocketException') ||
      s.contains('ClientException') ||
      s.contains('XMLHttpRequest') ||
      s.contains('Connection refused') ||
      s.contains('Failed host lookup')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi atau pastikan server berjalan.';
  }
  if (s.contains('TimeoutException')) {
    return 'Server terlalu lama merespons. Silakan coba lagi.';
  }
  return s.replaceFirst('Exception: ', '');
}

void showToast(BuildContext context, String msg, {bool error = false}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: error ? Colors.red.shade700 : kInk,
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
      ),
    );
}

/// "belum_bayar" -> "Belum Bayar"
String labelStatus(String status) {
  final s = status.replaceAll('_', ' ').trim();
  if (s.isEmpty) return '-';
  return s.split(' ').where((w) => w.isNotEmpty).map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
}

String formatIsoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Future<DateTime?> pilihTanggal(BuildContext context, {DateTime? awal, String? judul}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: awal ?? now,
    firstDate: DateTime(now.year - 5),
    lastDate: DateTime(now.year + 5, 12, 31),
    helpText: judul,
    cancelText: 'Batal',
    confirmText: 'Pilih',
  );
}

Widget statusBadge(String status) {
  final s = status.toLowerCase();
  Color bg;
  Color fg;
  if (s == 'lunas' || s == 'diterima' || s == 'disetujui' || s == 'selesai' || s == 'tersedia' || s == 'kosong' || s == 'aktif') {
    bg = const Color(0xFFD1FAE5);
    fg = const Color(0xFF047857);
  } else if (s == 'terisi' || s == 'diproses' || s == 'penghuni' || s == 'pengelola') {
    bg = kBrand.withValues(alpha: 0.12);
    fg = kBrand;
  } else if (s == 'menunggu' || s == 'menunggu_verifikasi' || s == 'pending' || s == 'perawatan' || s == 'calon_penghuni') {
    bg = const Color(0xFFFEF3C7);
    fg = const Color(0xFF92400E);
  } else {
    bg = const Color(0xFFFEE2E2);
    fg = const Color(0xFFB91C1C);
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
    child: Text(
      labelStatus(status),
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
    ),
  );
}

InputDecoration formDecoration(String label, {String? hint, IconData? icon, Widget? suffix}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon != null ? Icon(icon, size: 20) : null,
    suffixIcon: suffix,
  );
}

// ============================================================================
// KOMPONEN TAMPILAN
// ============================================================================

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color = Colors.white,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor ?? const Color(0x0F000000)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kInk)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: const TextStyle(fontSize: 13.5, color: kMuted, height: 1.3)),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.08), shape: BoxShape.circle),
            child: Icon(icon, size: 30, color: kBrand),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: kInk),
          ),
          if (message != null) ...[
            const SizedBox(height: 4),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: kMuted, height: 1.35),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class LoadingBox extends StatelessWidget {
  const LoadingBox({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

/// Deretan chip filter yang bisa digeser horizontal.
class FilterChipBar<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;
  final Color selectedColor;

  const FilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.padding = EdgeInsets.zero,
    this.selectedColor = kBrand,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final o in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(o.$2),
                selected: selected == o.$1,
                showCheckmark: false,
                selectedColor: selectedColor,
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selected == o.$1 ? selectedColor : kBrand.withValues(alpha: 0.25),
                  ),
                ),
                labelStyle: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected == o.$1 ? Colors.white : kInk,
                ),
                onSelected: (_) => onSelected(o.$1),
              ),
            ),
        ],
      ),
    );
  }
}

class KvRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const KvRow(this.label, this.value, {super.key, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13.5, color: kMuted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: valueColor ?? kInk),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris info dengan ikon (untuk kontak, alamat, dll).
class IconInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  const IconInfoRow({super.key, required this.icon, required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: kBrand),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12.5, color: kMuted)),
                const SizedBox(height: 1),
                Text(
                  value.isEmpty ? '-' : value,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: kInk),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final Color valueColor;
  final Color subColor;
  final Color iconColor;
  final VoidCallback? onTap;

  const MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    this.valueColor = kInk,
    this.subColor = kMuted,
    this.iconColor = kBrand,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 19, color: iconColor),
              ),
              const Spacer(),
              if (onTap != null) const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.black26),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: kMuted, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: valueColor)),
              ),
              const SizedBox(height: 2),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: subColor)),
            ],
          ),
        ],
      ),
    );
  }
}

class PillTag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;

  const PillTag(this.text, {super.key, this.bg = kCream, this.fg = kInk, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}

/// Gambar jaringan dengan placeholder saat memuat / gagal.
class NetImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final IconData icon;
  final double iconSize;

  const NetImage(this.url, {super.key, this.fit = BoxFit.cover, this.icon = Icons.bed_outlined, this.iconSize = 32});

  Widget _placeholder({bool loading = false}) {
    return Container(
      color: kCream,
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(icon, size: iconSize, color: kBrand.withValues(alpha: 0.7)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder();
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (_, child, progress) => progress == null ? child : _placeholder(loading: true),
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }
}

/// Banner gradien teal untuk sapaan / hero.
class GradientBanner extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  const GradientBanner({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kBrandDark, kBrand, kBrandLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }
}

/// Kotak pemilih foto dengan pratinjau.
class PhotoPickerTile extends StatelessWidget {
  final String label;
  final String hint;
  final PickedImageFile? file;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  const PhotoPickerTile({
    super.key,
    required this.label,
    this.hint = 'Format JPG / PNG',
    required this.file,
    required this.onPick,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    if (file != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Container(
              height: 170,
              width: double.infinity,
              color: const Color(0xFFF3F4F6),
              child: Image.memory(file!.bytes, fit: BoxFit.contain),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 18, 8, 8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xAA000000)],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        file!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(40, 36)),
                      onPressed: onPick,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Ganti'),
                    ),
                    if (onClear != null)
                      IconButton(
                        tooltip: 'Hapus foto',
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Material(
      color: kBrand.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: kBrand.withValues(alpha: 0.35), width: 1.2),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: kBrand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.add_photo_alternate_outlined, color: kBrand),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: kBrand)),
                    const SizedBox(height: 2),
                    Text(hint, style: const TextStyle(fontSize: 12.5, color: kMuted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: kBrand),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// BOTTOM SHEET STANDAR
// ============================================================================

Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 430),
    builder: builder,
  );
}

class AppSheet extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget? action;
  final Widget? header;
  final List<Widget> children;
  final Widget? footer;
  final EdgeInsetsGeometry contentPadding;

  const AppSheet({
    super.key,
    this.title,
    this.subtitle,
    this.action,
    this.header,
    required this.children,
    this.footer,
    this.contentPadding = const EdgeInsets.fromLTRB(20, 4, 20, 20),
  });

  Widget _handle({Color color = const Color(0x33000000)}) {
    return Container(
      width: 42,
      height: 5,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: mq.size.height * 0.92),
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null)
              Stack(
                children: [
                  header!,
                  Positioned(top: 10, left: 0, right: 0, child: Center(child: _handle(color: Colors.white70))),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                  ),
                ],
              )
            else
              Padding(padding: const EdgeInsets.only(top: 10), child: Center(child: _handle())),
            if (title != null)
              Padding(
                padding: EdgeInsets.fromLTRB(20, header != null ? 16 : 10, 8, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title!, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: kInk)),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(subtitle!, style: const TextStyle(fontSize: 13.5, color: kMuted)),
                          ],
                        ],
                      ),
                    ),
                    if (action != null) action!,
                    if (header == null)
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                padding: contentPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            if (footer != null)
              Container(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + mq.padding.bottom),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: kLine)),
                ),
                child: footer,
              )
            else
              SizedBox(height: mq.padding.bottom),
          ],
        ),
      ),
    );
  }
}

/// Dua tombol berdampingan untuk footer sheet (Batal + Aksi utama).
class SheetActions extends StatelessWidget {
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final bool loading;
  final String secondaryLabel;
  final VoidCallback? onSecondary;
  final Color? primaryColor;

  const SheetActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.loading = false,
    this.secondaryLabel = 'Batal',
    this.onSecondary,
    this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onSecondary ?? () => Navigator.pop(context),
            child: Text(secondaryLabel),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: FilledButton(
            style: primaryColor != null ? FilledButton.styleFrom(backgroundColor: primaryColor) : null,
            onPressed: loading ? null : onPrimary,
            child: loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                : Text(primaryLabel),
          ),
        ),
      ],
    );
  }
}

Future<bool> konfirmasiDialog(
  BuildContext context, {
  required String judul,
  required String isi,
  String labelYa = 'Ya, Lanjutkan',
  bool berbahaya = false,
  IconData icon = Icons.help_outline_rounded,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(icon, color: berbahaya ? kDanger : kBrand, size: 32),
      title: Text(judul, textAlign: TextAlign.center),
      content: Text(isi, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: berbahaya ? kDanger : kBrand),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(labelYa),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return res == true;
}

// ============================================================================
// APP BAR DASHBOARD
// ============================================================================

Widget kostkuLogo({double size = 34}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [kBrand, kBrandLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Icon(Icons.home_rounded, color: Colors.white, size: size * 0.58),
  );
}

PreferredSizeWidget buildDashboardAppBar({
  required BuildContext context,
  required String title,
  required String subtitle,
  required UserModel user,
  required int unreadCount,
  required VoidCallback onOpenNotif,
  required VoidCallback onLogout,
  required VoidCallback onBackToLanding,
  VoidCallback? onBack,
  List<(IconData, String, VoidCallback)> menuTambahan = const [],
}) {
  final inisial = user.nama.trim().isNotEmpty ? user.nama.trim()[0].toUpperCase() : 'U';

  return AppBar(
    toolbarHeight: 64,
    automaticallyImplyLeading: false,
    titleSpacing: onBack != null ? 0 : 16,
    leading: onBack != null
        ? IconButton(tooltip: 'Kembali', onPressed: onBack, icon: const Icon(Icons.arrow_back_rounded))
        : null,
    title: Row(
      children: [
        if (onBack == null) ...[kostkuLogo(), const SizedBox(width: 10)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kInk)),
              Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: kMuted)),
            ],
          ),
        ),
      ],
    ),
    actions: [
      IconButton(
        tooltip: 'Notifikasi',
        onPressed: onOpenNotif,
        icon: Badge(
          isLabelVisible: unreadCount > 0,
          backgroundColor: kAccent,
          label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
          child: const Icon(Icons.notifications_none_rounded, size: 26),
        ),
      ),
      PopupMenuButton<int>(
        tooltip: 'Akun',
        offset: const Offset(0, 56),
        onSelected: (v) async {
          if (v == 1) {
            onBackToLanding();
          } else if (v == 2) {
            final ok = await konfirmasiDialog(
              context,
              judul: 'Keluar dari akun?',
              isi: 'Anda perlu masuk kembali untuk mengakses dashboard.',
              labelYa: 'Keluar',
              berbahaya: true,
              icon: Icons.logout_rounded,
            );
            if (ok) onLogout();
          } else if (v >= 10 && v - 10 < menuTambahan.length) {
            menuTambahan[v - 10].$3();
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem<int>(
            enabled: false,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: kBrand,
                  child: Text(inisial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, color: kInk, fontSize: 14.5)),
                      Text(user.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kMuted, fontSize: 12.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
          for (int i = 0; i < menuTambahan.length; i++)
            PopupMenuItem<int>(
              value: 10 + i,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(menuTambahan[i].$1, color: kBrand),
                title: Text(menuTambahan[i].$2),
              ),
            ),
          const PopupMenuItem<int>(
            value: 1,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.storefront_outlined, color: kBrand),
              title: Text('Lihat Katalog Kos'),
            ),
          ),
          const PopupMenuItem<int>(
            value: 2,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.logout_rounded, color: kDanger),
              title: Text('Keluar', style: TextStyle(color: kDanger, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.only(left: 4, right: 14),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: kBrand,
            child: Text(inisial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
      ),
    ],
  );
}

// ============================================================================
// NOTIFIKASI
// ============================================================================

IconData _ikonNotif(String tipe) {
  final t = tipe.toLowerCase();
  if (t.contains('tagihan')) return Icons.receipt_long_outlined;
  if (t.contains('bayar') || t.contains('pembayaran')) return Icons.payments_outlined;
  if (t.contains('tiket')) return Icons.build_outlined;
  if (t.contains('sewa')) return Icons.vpn_key_outlined;
  return Icons.notifications_none_rounded;
}

Future<void> showNotifikasiSheet({
  required BuildContext context,
  required VoidCallback onChanged,
}) async {
  List<NotifikasiModel> list = const [];
  bool memuat = true;
  bool started = false;

  await showAppSheet(
    context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          if (!started) {
            started = true;
            KostkuApi.getNotifikasi().then((res) {
              if (ctx.mounted) {
                setModal(() {
                  list = res;
                  memuat = false;
                });
              }
            }).catchError((_) {
              if (ctx.mounted) setModal(() => memuat = false);
            });
          }

          final adaBelum = list.any((n) => !n.dibaca);

          return AppSheet(
            title: 'Notifikasi',
            subtitle: memuat ? 'Memuat…' : '${list.where((n) => !n.dibaca).length} belum dibaca',
            action: adaBelum
                ? TextButton(
                    onPressed: () async {
                      try {
                        await KostkuApi.bacaSemuaNotifikasi();
                        setModal(() {
                          for (final n in list) {
                            n.dibaca = true;
                          }
                        });
                        onChanged();
                      } catch (_) {}
                    },
                    child: const Text('Baca semua'),
                  )
                : null,
            contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            children: [
              if (memuat)
                const LoadingBox()
              else if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'Belum ada notifikasi',
                    message: 'Info tagihan, pembayaran, dan tiket akan muncul di sini.',
                  ),
                )
              else
                ...list.map((n) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Material(
                      color: n.dibaca ? Colors.white : kBrand.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          if (!n.dibaca) {
                            try {
                              await KostkuApi.bacaNotifikasi(n.id);
                              setModal(() => n.dibaca = true);
                              onChanged();
                            } catch (_) {}
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: (n.dibaca ? kMuted : kBrand).withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(_ikonNotif(n.tipe), size: 20, color: n.dibaca ? kMuted : kBrand),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            n.judul,
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: n.dibaca ? FontWeight.w600 : FontWeight.w800,
                                              color: kInk,
                                            ),
                                          ),
                                        ),
                                        if (!n.dibaca)
                                          Container(
                                            width: 9,
                                            height: 9,
                                            decoration: const BoxDecoration(color: kAccent, shape: BoxShape.circle),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(n.isi, style: const TextStyle(fontSize: 13.5, color: kInk, height: 1.35)),
                                    const SizedBox(height: 4),
                                    Text(
                                      KostkuApi.formatTanggal(n.createdAt),
                                      style: const TextStyle(fontSize: 12, color: kMuted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      );
    },
  );
}

// ============================================================================
// ZOOM GAMBAR
// ============================================================================

Future<void> showImageZoomDialog(BuildContext context, String imageUrl, {String title = 'Bukti Transfer'}) async {
  final TransformationController ctrl = TransformationController();
  double currentScale = 1.0;

  await showDialog(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setDialog) {
          void applyScale(double next) {
            currentScale = next.clamp(1.0, 4.0);
            ctrl.value = Matrix4.diagonal3Values(currentScale, currentScale, 1.0);
            setDialog(() {});
          }

          return Dialog.fullscreen(
            backgroundColor: Colors.black.withValues(alpha: 0.94),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Tutup',
                          style: IconButton.styleFrom(backgroundColor: Colors.white12),
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: InteractiveViewer(
                      transformationController: ctrl,
                      minScale: 1.0,
                      maxScale: 4.0,
                      onInteractionEnd: (_) {
                        final s = ctrl.value.getMaxScaleOnAxis();
                        if ((s - currentScale).abs() > 0.01) setDialog(() => currentScale = s);
                      },
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text(
                              'Gagal memuat gambar',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Perkecil',
                          onPressed: currentScale > 1.0 ? () => applyScale(currentScale - 0.5) : null,
                          icon: const Icon(Icons.remove_rounded),
                        ),
                        Container(
                          width: 72,
                          alignment: Alignment.center,
                          child: Text(
                            '${(currentScale * 100).round()}%',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Perbesar',
                          onPressed: currentScale < 4.0 ? () => applyScale(currentScale + 0.5) : null,
                          icon: const Icon(Icons.add_rounded),
                        ),
                        const SizedBox(width: 12),
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.white12),
                          onPressed: () => applyScale(1.0),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

// ============================================================================
// PERINGATAN & PEMBAYARAN TAGIHAN / TUNGGAKAN (SEMUA PERAN AKUN)
// ============================================================================

bool isTagihanBelumBayar(Map<String, dynamic> t) {
  final s = (t['status'] ?? '').toString().toLowerCase();
  return s == 'belum_bayar' || s == 'belum_lunas';
}

/// Banner peringatan untuk akun yang memiliki tagihan belum dibayar / tunggakan.
class TagihanPeringatanBanner extends StatelessWidget {
  final List<Map<String, dynamic>> tagihanAktif;
  final VoidCallback onTap;
  final EdgeInsetsGeometry margin;

  const TagihanPeringatanBanner({
    super.key,
    required this.tagihanAktif,
    required this.onTap,
    this.margin = const EdgeInsets.fromLTRB(16, 12, 16, 0),
  });

  @override
  Widget build(BuildContext context) {
    if (tagihanAktif.isEmpty) return const SizedBox.shrink();
    final total = tagihanAktif.fold<int>(0, (sum, t) => sum + ((t['nominal'] as num?)?.toInt() ?? 0));
    final telatCount = tagihanAktif.where((t) => t['terlambat'] == true).length;
    final adaTelat = telatCount > 0;

    return Padding(
      padding: margin,
      child: Material(
        color: adaTelat ? const Color(0xFFFEF2F2) : const Color(0xFFFFF7ED),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: adaTelat ? Colors.red.shade300 : kAccent.withValues(alpha: 0.5), width: 1.2),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (adaTelat ? kDanger : kAccent).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    adaTelat ? Icons.warning_amber_rounded : Icons.receipt_long_rounded,
                    color: adaTelat ? kDanger : kAccent,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        adaTelat ? 'Anda Memiliki Tunggakan Tagihan!' : 'Ada Tagihan Belum Dibayar',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: adaTelat ? kDanger : const Color(0xFF9A3412),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tagihanAktif.length} tagihan (${KostkuApi.rupiah(total)})${adaTelat ? ' · $telatCount lewat jatuh tempo' : ''}. Ketuk untuk bayar.',
                        style: const TextStyle(fontSize: 12.5, color: kInk, height: 1.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: adaTelat ? kDanger : kAccent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal unggah bukti transfer pembayaran tagihan (dapat dipakai oleh penghuni maupun eks-penghuni/calon penghuni).
Future<bool> showUnggahBuktiSheet({
  required BuildContext context,
  required Map<String, dynamic> tagihan,
  KosInfo? kos,
}) async {
  final nominal = (tagihan['nominal'] as num?)?.toInt() ?? 0;
  final jumlahCtrl = TextEditingController(text: nominal.toString());
  final metodeCtrl = TextEditingController(text: kos != null ? 'Transfer Bank ${kos.bank}' : 'Transfer Bank');
  final catatanCtrl = TextEditingController();
  PickedImageFile? bukti;
  bool mengunggah = false;
  bool berhasil = false;
  String? err;

  await showAppSheet(
    context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          return AppSheet(
            title: 'Unggah Bukti Transfer',
            subtitle: 'Periode ${tagihan['bulan'] ?? tagihan['periode']} · ${KostkuApi.rupiah(nominal)}',
            footer: SheetActions(
              primaryLabel: mengunggah ? 'Mengunggah…' : 'Kirim Bukti',
              loading: mengunggah,
              onPrimary: () async {
                if (bukti == null) {
                  setModal(() => err = 'Pilih foto bukti transfer terlebih dahulu.');
                  return;
                }
                setModal(() {
                  mengunggah = true;
                  err = null;
                });
                try {
                  await KostkuApi.uploadBuktiPembayaran(
                    tagihanId: (tagihan['id'] as num).toInt(),
                    bukti: bukti!,
                    jumlah: int.tryParse(jumlahCtrl.text) ?? nominal,
                    metode: metodeCtrl.text.trim().isEmpty ? 'Transfer Bank' : metodeCtrl.text.trim(),
                    catatan: catatanCtrl.text.trim(),
                  );
                  berhasil = true;
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                } catch (e) {
                  setModal(() {
                    mengunggah = false;
                    err = pesanGalat(e);
                  });
                }
              },
            ),
            children: [
              if (kos != null && kos.nomorRekening.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: kCream, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Rekening Tujuan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kBrand)),
                            const SizedBox(height: 2),
                            Text('${kos.bank} · ${kos.nomorRekening}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                            Text('a.n. ${kos.atasNama}', style: const TextStyle(fontSize: 12.5, color: kMuted)),
                          ],
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: 'Salin rekening',
                        style: IconButton.styleFrom(
                          foregroundColor: kBrand,
                          side: BorderSide(color: kBrand.withValues(alpha: 0.35)),
                        ),
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: kos.nomorRekening));
                          if (ctx.mounted) showToast(ctx, 'Nomor rekening disalin.');
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: jumlahCtrl,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: formDecoration('Jumlah Transfer'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: metodeCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: formDecoration('Metode'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PhotoPickerTile(
                label: 'Pilih Foto Bukti Transfer',
                hint: 'Format JPG / PNG / WEBP',
                file: bukti,
                onPick: () async {
                  final img = await KostkuApi.pickImage();
                  if (img != null) {
                    setModal(() {
                      bukti = img;
                      err = null;
                    });
                  }
                },
                onClear: () => setModal(() => bukti = null),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: catatanCtrl,
                textInputAction: TextInputAction.done,
                decoration: formDecoration('Catatan (opsional)'),
              ),
              if (err != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Text(err!, style: TextStyle(fontSize: 13, color: Colors.red.shade800)),
                ),
              ],
            ],
          );
        },
      );
    },
  );
  jumlahCtrl.dispose();
  metodeCtrl.dispose();
  catatanCtrl.dispose();
  return berhasil;
}

/// Modal daftar tagihan & pembayaran bagi akun apapun (termasuk calon penghuni / eks penghuni) yang punya tagihan.
Future<void> showTagihanTunggakanSheet({
  required BuildContext context,
  required List<Map<String, dynamic>> tagihanList,
  KosInfo? kos,
  required VoidCallback onPaid,
}) async {
  List<Map<String, dynamic>> currentList = List<Map<String, dynamic>>.from(tagihanList);

  await showAppSheet(
    context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          final belumBayar = currentList.where(isTagihanBelumBayar).toList();
          final lainnya = currentList.where((t) => !isTagihanBelumBayar(t)).toList();

          return AppSheet(
            title: 'Tagihan & Tunggakan Anda',
            subtitle: belumBayar.isNotEmpty
                ? '${belumBayar.length} tagihan perlu segera dibayarkan'
                : 'Semua tagihan sedang diproses atau lunas',
            children: [
              if (currentList.isEmpty)
                const EmptyState(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Tidak ada tagihan',
                  message: 'Anda tidak memiliki tagihan saat ini.',
                )
              else ...[
                for (final t in [...belumBayar, ...lainnya]) ...[
                  Builder(
                    builder: (_) {
                      final k = t['kamar'] is Map ? t['kamar'] as Map : const {};
                      final status = (t['status'] ?? '').toString();
                      final bisaBayar = isTagihanBelumBayar(t);
                      return AppCard(
                        margin: const EdgeInsets.only(bottom: 10),
                        borderColor: t['terlambat'] == true && bisaBayar ? Colors.red.shade200 : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Periode ${t['bulan'] ?? t['periode']}',
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                                  ),
                                ),
                                statusBadge(status),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Kamar ${k['kode'] ?? t['kamarId']} · Tempo ${KostkuApi.formatTanggal(t['jatuhTempo']?.toString())}',
                              style: const TextStyle(fontSize: 12.5, color: kMuted),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  KostkuApi.rupiah((t['nominal'] as num?) ?? 0),
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: kBrand),
                                ),
                                const Spacer(),
                                if (t['terlambat'] == true && bisaBayar)
                                  PillTag('Telat ${t['hariTerlambat']} hr', bg: Colors.red.shade50, fg: kDanger),
                              ],
                            ),
                            if (bisaBayar) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                                  onPressed: () async {
                                    final ok = await showUnggahBuktiSheet(
                                      context: ctx,
                                      tagihan: t,
                                      kos: kos,
                                    );
                                    if (ok) {
                                      onPaid();
                                      try {
                                        final refreshed = await KostkuApi.getTagihanSaya();
                                        if (ctx.mounted) {
                                          setModal(() => currentList = refreshed);
                                          showToast(ctx, 'Bukti transfer berhasil diunggah dan menunggu verifikasi pengelola.');
                                        }
                                      } catch (_) {}
                                    }
                                  },
                                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                                  label: const Text('Bayar / Unggah Bukti'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ],
          );
        },
      );
    },
  );
}
