import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/currency_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CurrencyProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Converter', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (provider.isUsingCachedData)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(8)),
                child: const Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.deepOrange),
                    SizedBox(width: 10),
                    Expanded(child: Text('Offline Mode: Showing last cached rates.', style: TextStyle(color: Colors.deepOrange))),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            
            // Amount Input
            TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.attach_money),
              ),
              onChanged: (value) {
                provider.setAmount(double.tryParse(value) ?? 0.0);
              },
            ),
            const SizedBox(height: 20),

            // Currency Selectors
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildDropdown(
                  value: provider.baseCurrency,
                  items: provider.availableCurrencies,
                  onChanged: (val) => provider.setBaseCurrency(val!),
                  label: 'From',
                ),
                const Icon(Icons.swap_horiz, size: 32, color: Colors.blueAccent),
                _buildDropdown(
                  value: provider.targetCurrency,
                  items: provider.availableCurrencies,
                  onChanged: (val) => provider.setTargetCurrency(val!),
                  label: 'To',
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Results Display
            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.errorMessage.isNotEmpty && !provider.isUsingCachedData)
              Center(
                child: Text(provider.errorMessage, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center),
              )
            else
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30.0, horizontal: 20.0),
                  child: Column(
                    children: [
                      const Text('Converted Amount', style: TextStyle(fontSize: 18, color: Colors.black54)),
                      const SizedBox(height: 10),
                      Text(
                        '${provider.convertedAmount.toStringAsFixed(2)} ${provider.targetCurrency}',
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                      ),
                    ],
                  ),
                ),
              ),
              
            const Spacer(),
            const Center(
              child: Text('Live Rates via Frankfurter API', style: TextStyle(color: Colors.grey, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({required String value, required List<String> items, required Function(String?) onChanged, required String label}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        DropdownButton<String>(
          value: value,
          underline: Container(height: 2, color: Colors.blueAccent),
          items: items.map((String currency) {
            return DropdownMenuItem(value: currency, child: Text(currency, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500)));
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}