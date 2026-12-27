import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show ChangeNotifierProvider;

import '../../../core/auth/auth_providers.dart';

import '../farmers/farmer_controller.dart';
import '../farmers/farmer_model.dart';
import '../farmers/farmer_repository.dart';

import 'collector_loan_model.dart';
import 'collector_loan_repository.dart';

final collectorLoanRepositoryProvider = Provider<CollectorLoanRepository>((
  ref,
) {
  return CollectorLoanRepository(ref.read(apiClientProvider));
});

final collectorLoanControllerProvider =
    ChangeNotifierProvider.autoDispose<CollectorLoanController>((ref) {
      return CollectorLoanController(
        ref.read(collectorLoanRepositoryProvider),
        ref.read(farmerRepositoryProvider),
      );
    });

class CollectorLoanController extends ChangeNotifier {
  CollectorLoanController(this._repository, this._farmerRepository);

  final CollectorLoanRepository _repository;
  final FarmerRepository _farmerRepository;

  List<Farmer> _farmers = [];

  List<CollectorLoan> _loans = [];

  Farmer? _selectedFarmer;

  bool _loadingFarmers = false;
  bool _loadingLoans = false;

  bool _disposed = false;

  String? _error;

  int _loanRequestVersion = 0;
  int _farmerRequestVersion = 0;

  List<Farmer> get farmers => List.unmodifiable(_farmers);

  List<CollectorLoan> get loans => List.unmodifiable(_loans);

  Farmer? get selectedFarmer => _selectedFarmer;

  bool get loadingFarmers => _loadingFarmers;
  bool get loadingLoans => _loadingLoans;

  bool get isLoading => _loadingFarmers || _loadingLoans;

  String? get error => _error;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> initialize() async {
    if (_disposed) return;

    final version = ++_farmerRequestVersion;

    _loanRequestVersion++;

    final previousId = _selectedFarmer?.farmerId;

    _loadingFarmers = true;
    _loadingLoans = false;
    _error = null;

    _notify();

    try {
      final allFarmers = <String, Farmer>{};

      int page = 1;

      while (true) {
        final result = await _farmerRepository.getFarmers(
          page: page,
          pageSize: 20,
        );

        if (_disposed || version != _farmerRequestVersion) {
          return;
        }

        for (final farmer in result.items) {
          allFarmers[farmer.farmerId] = farmer;
        }

        if (page >= result.totalPages || result.items.isEmpty) {
          break;
        }

        page++;
      }

      _farmers = allFarmers.values.toList();

      _farmers.sort(
        (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
      );

      if (_farmers.isEmpty) {
        _selectedFarmer = null;
        _loans = [];
        return;
      }

      _selectedFarmer = _farmers.firstWhere(
        (f) => f.farmerId == previousId,
        orElse: () => _farmers.first,
      );

      await loadLoans();
    } catch (error) {
      if (!_disposed && version == _farmerRequestVersion) {
        _error = _farmerRepository.getErrorMessage(error);
      }
    } finally {
      if (!_disposed && version == _farmerRequestVersion) {
        _loadingFarmers = false;
        _notify();
      }
    }
  }

  Future<void> selectFarmer(String farmerId) async {
    if (_disposed || _loadingFarmers) return;

    final farmer = _farmers.firstWhere((item) => item.farmerId == farmerId);

    _selectedFarmer = farmer;

    _loans = [];
    _error = null;

    await loadLoans();
  }

  Future<void> loadLoans() async {
    if (_disposed) return;

    final farmer = _selectedFarmer;

    if (farmer == null) return;

    final version = ++_loanRequestVersion;

    _loadingLoans = true;
    _error = null;
    _loans = [];

    _notify();

    try {
      final result = await _repository.getLoans(farmerId: farmer.farmerId);

      if (_disposed || version != _loanRequestVersion) {
        return;
      }

      _loans = result;
    } catch (error) {
      if (!_disposed && version == _loanRequestVersion) {
        _error = _repository.getErrorMessage(error);
      }
    } finally {
      if (!_disposed && version == _loanRequestVersion) {
        _loadingLoans = false;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _loanRequestVersion++;
    _farmerRequestVersion++;

    super.dispose();
  }
}
