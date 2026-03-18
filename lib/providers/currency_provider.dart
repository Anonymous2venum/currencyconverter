import 'package:flutter/material.dart';
import '../services/currency_repository.dart';

class CurrencyProvider with ChangeNotifier {
  final CurrencyRepository _repository = CurrencyRepository();
  
  String _baseCurrency = 'USD';
  String _targetCurrency = 'EUR';
  double _amount = 1.0;
  double _convertedAmount = 0.0;
  
  bool _isLoading = false;
  String _errorMessage = '';
  bool _isUsingCachedData = false;

  Map<String, dynamic> _rates = {};

  final List<String> availableCurrencies = ['USD', 'EUR', 'GBP', 'JPY', 'AUD', 'CAD', 'CHF', 'CNY', 'NZD', 'INR', 'PKR'];

  CurrencyProvider() {
    fetchRates();
  }

  // Getters
  String get baseCurrency => _baseCurrency;
  String get targetCurrency => _targetCurrency;
  double get amount => _amount;
  double get convertedAmount => _convertedAmount;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isUsingCachedData => _isUsingCachedData;

  void setBaseCurrency(String currency) {
    if (_baseCurrency != currency) {
      _baseCurrency = currency;
      fetchRates();
    }
  }

  void setTargetCurrency(String currency) {
    _targetCurrency = currency;
    _calculateConversion();
  }

  void setAmount(double amount) {
    _amount = amount;
    _calculateConversion();
  }

  Future<void> fetchRates() async {
    _isLoading = true;
    _errorMessage = '';
    _isUsingCachedData = false;
    notifyListeners();

    try {
      _rates = await _repository.fetchRates(_baseCurrency);
      _rates[_baseCurrency] = 1.0; // API omits base currency from rates, so we add it manually
      _calculateConversion();
    } catch (e) {
      _errorMessage = e.toString();
      if (_errorMessage.contains('internet')) {
         _isUsingCachedData = true;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateConversion() {
    if (_rates.isNotEmpty && _rates.containsKey(_targetCurrency)) {
      double rate = (_rates[_targetCurrency] as num).toDouble();
      _convertedAmount = _amount * rate;
    } else {
      _convertedAmount = 0.0;
    }
    notifyListeners();
  }
}