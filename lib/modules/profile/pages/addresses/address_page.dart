import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../controllers/address_controller.dart';
import '../../models/address_model.dart';

class AddressPage extends ConsumerWidget {
  const AddressPage({super.key, this.onAddressSelected});

  final ValueChanged<AddressModel>? onAddressSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final addressesAsync = ref.watch(addressListProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text(
          'Alamat Tersimpan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: addressesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(addressListProvider),
        ),
        data: (addresses) {
          if (addresses.isEmpty) {
            return const _EmptyView();
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: addresses.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) => _AddressCard(
              address: addresses[index],
              isDark: isDark,
              onTap: onAddressSelected == null
                  ? null
                  : () => onAddressSelected!(addresses[index]),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAddressSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Alamat'),
      ),
    );
  }

  Future<void> _showAddAddressSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SizedBox(
        height: MediaQuery.sizeOf(context).height,
        child: const _AddAddressSheet(),
      ),
    );
  }
}

class _AddAddressSheet extends ConsumerStatefulWidget {
  const _AddAddressSheet();

  @override
  ConsumerState<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends ConsumerState<_AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _recipientController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _districtController = TextEditingController();
  final _provinceCodeController = TextEditingController();
  final _cityCodeController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _districtFocusNode = FocusNode();

  Timer? _districtDebounce;
  int _districtSearchRequest = 0;
  List<DistrictModel> _districts = [];
  DistrictModel? _selectedDistrict;
  String? _districtError;
  bool _isSearchingDistrict = false;
  bool _isSubmitting = false;
  bool _isDefault = false;

  String? _requiredValidator(String? value, String message) {
    return value == null || value.trim().isEmpty ? message : null;
  }

  @override
  void dispose() {
    _districtDebounce?.cancel();
    _labelController.dispose();
    _recipientController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    _provinceCodeController.dispose();
    _cityCodeController.dispose();
    _postalCodeController.dispose();
    _districtFocusNode.dispose();
    super.dispose();
  }

  Future<void> _searchDistrict(String query) async {
    _districtDebounce?.cancel();
    final requestId = ++_districtSearchRequest;
    final normalizedQuery = query.trim();
    if (normalizedQuery.length < 2) {
      setState(() {
        _districts = [];
        _districtError = null;
        _isSearchingDistrict = false;
      });
      return;
    }

    _districtDebounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() {
        _districtError = null;
        _isSearchingDistrict = true;
      });
      try {
        final districts = await ref
            .read(addressControllerProvider)
            .searchDistrict(normalizedQuery);
        if (!mounted || requestId != _districtSearchRequest) return;
        setState(() {
          _districts = districts;
          _isSearchingDistrict = false;
        });
      } catch (error) {
        if (!mounted || requestId != _districtSearchRequest) return;
        setState(() {
          _districts = [];
          _districtError = _errorMessage(
            error,
            fallback: 'Pencarian kecamatan gagal',
          );
          _isSearchingDistrict = false;
        });
      }
    });
  }

  void _selectDistrict(DistrictModel district) {
    setState(() {
      _selectedDistrict = district;
      _districtController.text = district.toString();
      _provinceCodeController.text = district.provinceCode;
      _cityCodeController.text = district.cityCode;
      _postalCodeController.text = district.zipCode;
      _districts = [];
    });
    _districtFocusNode.unfocus();
  }

  void _clearDistrictLocation() {
    _provinceCodeController.clear();
    _cityCodeController.clear();
    _postalCodeController.clear();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(addressControllerProvider)
          .createAddress(
            label: _labelController.text.trim(),
            recipientName: _recipientController.text.trim(),
            phone: _phoneController.text.trim(),
            provinceCode: _provinceCodeController.text.trim(),
            cityCode: _cityCodeController.text.trim(),
            districtCode: _selectedDistrict!.districtCode,
            postalCode: _postalCodeController.text.trim(),
            addressDetail: _addressController.text.trim(),
            rajaongkirDistrictId: _selectedDistrict!.id,
            isDefault: _isDefault,
          );

      if (!mounted) return;
      ref.invalidate(addressListProvider);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Alamat berhasil ditambahkan')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_errorMessage(error))));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _errorMessage(
    Object error, {
    String fallback = 'Alamat gagal ditambahkan',
  }) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text(
          'Tambah Alamat',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          children: [
            TextFormField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: 'Label Alamat *',
                hintText: 'Contoh: Rumah atau Kantor',
              ),
              validator: (value) =>
                  _requiredValidator(value, 'Label alamat wajib diisi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _recipientController,
              decoration: const InputDecoration(labelText: 'Nama Penerima *'),
              validator: (value) =>
                  _requiredValidator(value, 'Nama penerima wajib diisi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor Telepon *'),
              validator: (value) =>
                  _requiredValidator(value, 'Nomor telepon wajib diisi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Detail Alamat *',
                alignLabelWithHint: true,
              ),
              validator: (value) =>
                  _requiredValidator(value, 'Detail alamat wajib diisi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _districtController,
              focusNode: _districtFocusNode,
              decoration: InputDecoration(
                labelText: 'Kecamatan *',
                hintText: 'Ketik nama kecamatan',
                suffixIcon: _isSearchingDistrict
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
              onChanged: (value) {
                if (_selectedDistrict != null &&
                    value != _selectedDistrict.toString()) {
                  setState(() {
                    _selectedDistrict = null;
                    _clearDistrictLocation();
                  });
                }
                _searchDistrict(value);
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Kecamatan wajib dipilih';
                }
                if (_selectedDistrict == null) {
                  return 'Pilih kecamatan dari hasil pencarian';
                }
                return null;
              },
            ),
            if (_districts.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.muted : AppColors.divider,
                  ),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: _districts.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final district = _districts[index];
                    return ListTile(
                      title: Text(district.name),
                      subtitle: district.zipCode.isEmpty
                          ? null
                          : Text('Kode pos ${district.zipCode}'),
                      onTap: () => _selectDistrict(district),
                    );
                  },
                ),
              ),
            ],
            if (_districtError != null) ...[
              const SizedBox(height: 8),
              Text(
                _districtError!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _provinceCodeController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Kode Provinsi *',
                hintText: 'Terisi otomatis dari kecamatan',
              ),
              validator: (value) =>
                  _requiredValidator(value, 'Kode provinsi wajib diisi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cityCodeController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Kode Kota *',
                hintText: 'Terisi otomatis dari kecamatan',
              ),
              validator: (value) =>
                  _requiredValidator(value, 'Kode kota wajib diisi'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _postalCodeController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Kode Pos *',
                hintText: 'Terisi otomatis dari kecamatan',
              ),
              validator: (value) =>
                  _requiredValidator(value, 'Kode pos wajib diisi'),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Jadikan alamat utama'),
              value: _isDefault,
              onChanged: (value) => setState(() => _isDefault = value),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Alamat'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends ConsumerStatefulWidget {
  const _AddressCard({required this.address, required this.isDark, this.onTap});

  final AddressModel address;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  ConsumerState<_AddressCard> createState() => _AddressCardState();
}

class _AddressCardState extends ConsumerState<_AddressCard> {
  bool _isSettingDefault = false;

  Future<void> _setDefault() async {
    setState(() => _isSettingDefault = true);
    try {
      await ref
          .read(addressControllerProvider)
          .setDefaultAddress(widget.address.id);
      if (!mounted) return;
      ref.invalidate(addressListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat utama berhasil diperbarui')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_errorMessage(error))));
    } finally {
      if (mounted) setState(() => _isSettingDefault = false);
    }
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    }
    return 'Alamat utama gagal diperbarui';
  }

  @override
  Widget build(BuildContext context) {
    final address = widget.address;
    final isDark = widget.isDark;

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: address.isDefault
              ? Border.all(color: AppColors.primary.withValues(alpha: 0.45))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    address.label.isNotEmpty ? address.label : 'Alamat',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.ink,
                    ),
                  ),
                ),
                if (address.isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Utama',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              address.recipientName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.ink,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              address.phone,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.muted : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              address.addressDetail,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: isDark ? Colors.white70 : AppColors.ink,
              ),
            ),
            if (address.postalCode.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Kode pos ${address.postalCode}',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.muted : Colors.grey[600],
                ),
              ),
            ],
            if (!address.isDefault) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isSettingDefault ? null : _setDefault,
                  icon: _isSettingDefault
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    _isSettingDefault
                        ? 'Memperbarui...'
                        : 'Jadikan Alamat Utama',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_off_outlined, size: 52, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'Belum ada alamat tersimpan',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 52,
              color: Colors.grey,
            ),
            const SizedBox(height: 12),
            const Text(
              'Alamat gagal dimuat',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Coba Lagi')),
          ],
        ),
      ),
    );
  }
}
