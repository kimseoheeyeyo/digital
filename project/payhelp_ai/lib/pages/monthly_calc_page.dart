import 'package:flutter/material.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart';

class MonthlyCalcPage extends StatefulWidget {
  const MonthlyCalcPage({super.key});

  @override
  State<MonthlyCalcPage> createState() => _MonthlyCalcPageState();
}

class _MonthlyCalcPageState extends State<MonthlyCalcPage> {
  final hourlyController = TextEditingController();
  final hoursPerDayController = TextEditingController();
  final daysPerWeekController = TextEditingController();
  final weeksController = TextEditingController();
  final actualReceivedController = TextEditingController();

  static const int minimumWage = 10030;

  int? expectedWage;
  int? actualReceived;
  int? difference;
  bool isBelowMinimum = false;
  bool isWageDelayed = false;

  void calculateWage() {
    final hourly = int.tryParse(hourlyController.text) ?? 0;
    final hoursPerDay = int.tryParse(hoursPerDayController.text) ?? 0;
    final daysPerWeek = int.tryParse(daysPerWeekController.text) ?? 0;
    final weeks = int.tryParse(weeksController.text) ?? 0;
    final actual = int.tryParse(actualReceivedController.text);

    final expected = hourly * hoursPerDay * daysPerWeek * weeks;
    final diff = (actual != null) ? actual - expected : null;

    setState(() {
      expectedWage = expected;
      actualReceived = actual;
      difference = diff;
      isBelowMinimum = hourly < minimumWage;
      isWageDelayed = diff != null && diff < 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LangService.t('monthly_calc_page.title'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputField(
                LangService.t('monthly_calc_page.input_hourly_wage'),
                hourlyController),
            const SizedBox(height: 12),
            _buildInputField(
                LangService.t('monthly_calc_page.input_hours_per_day'),
                hoursPerDayController),
            const SizedBox(height: 12),
            _buildInputField(
                LangService.t('monthly_calc_page.input_days_per_week'),
                daysPerWeekController),
            const SizedBox(height: 12),
            _buildInputField(
                LangService.t('monthly_calc_page.input_weeks'),
                weeksController),
            const SizedBox(height: 12),
            _buildInputField(
                LangService.t('monthly_calc_page.input_actual_received'),
                actualReceivedController),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: calculateWage,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(LangService.t('monthly_calc_page.button_calculate')),
            ),

            const SizedBox(height: 32),

            if (expectedWage != null) ...[
              _buildResultText(
                  LangService.t('monthly_calc_page.result_expected_wage'), expectedWage!),
              if (actualReceived != null)
                _buildResultText(
                    LangService.t('monthly_calc_page.result_actual_received'), actualReceived!),
              if (difference != null)
                _buildResultText(
                    LangService.t('monthly_calc_page.result_difference'), difference!),

              const SizedBox(height: 16),

              if (isWageDelayed)
                Text(
                  LangService.t('monthly_calc_page.alert_unpaid_wages'),
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                )
              else if (actualReceived != null)
                Text(
                  LangService.t('monthly_calc_page.alert_no_unpaid'),
                  style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                ),

              if (isBelowMinimum)
                Text(
                  LangService.t('monthly_calc_page.alert_minimum_violation'),
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),

              const SizedBox(height: 12),
              Text(
                LangService.t('monthly_calc_page.notice_minimum_wage'),
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        hintStyle: const TextStyle(color: Colors.grey),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildResultText(String label, int value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        '$label: ${_format(value)}원',
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _format(int value) {
    return value.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
  }
}
