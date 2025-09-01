import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../features/chat/lang_service.dart'; // 다국어 처리

class CalendarCalcPage extends StatefulWidget {
  const CalendarCalcPage({super.key});

  @override
  State<CalendarCalcPage> createState() => _CalendarCalcPageState();
}

class _CalendarCalcPageState extends State<CalendarCalcPage> {
  final hourlyController = TextEditingController();
  final actualReceivedController = TextEditingController();
  final Map<DateTime, TextEditingController> workHoursMap = {};

  final Set<DateTime> selectedDates = {};

  static const int minimumWage = 10030;

  int? expectedWage;
  int? actualReceived;
  int? difference;
  bool isBelowMinimum = false;
  bool isWageDelayed = false;

  void calculateWage() {
    final hourly = int.tryParse(hourlyController.text) ?? 0;
    final actual = int.tryParse(actualReceivedController.text);

    int totalHours = 0;
    for (var date in selectedDates) {
      final controller = workHoursMap[date];
      if (controller != null) {
        totalHours += int.tryParse(controller.text) ?? 0;
      }
    }

    final expected = hourly * totalHours;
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
  void dispose() {
    hourlyController.dispose();
    actualReceivedController.dispose();
    for (var controller in workHoursMap.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sortedDates = selectedDates.toList()..sort((a, b) => a.compareTo(b));

    return Scaffold(
      appBar: AppBar(
        title: Text(LangService.t('calendar_calc_page.page_title')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputField(
              LangService.t('calendar_calc_page.hourly_wage'),
              LangService.t('calendar_calc_page.hourly_wage_hint'),
              hourlyController,
            ),
            const SizedBox(height: 8),
            Text(
              LangService.t('calendar_calc_page.minimum_wage_notice'),
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            CalendarDatePicker(
              initialDate: DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              onDateChanged: (date) {
                setState(() {
                  if (selectedDates.contains(date)) {
                    selectedDates.remove(date);
                    workHoursMap.remove(date);
                  } else {
                    selectedDates.add(date);
                    workHoursMap[date] = TextEditingController();
                  }
                });
              },
            ),
            if (selectedDates.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                LangService.t('calendar_calc_page.work_time_label'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...sortedDates.map((date) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(DateFormat('MM/dd').format(date)),
                    ),
                    Expanded(
                      flex: 5,
                      child: TextField(
                        controller: workHoursMap[date],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: LangService.t('calendar_calc_page.work_hour_hint'),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 12),
              _buildInputField(
                LangService.t('calendar_calc_page.actual_amount_received_label'),
                LangService.t('calendar_calc_page.actual_amount_received_hint'),
                actualReceivedController,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: calculateWage,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: Text(LangService.t('calendar_calc_page.calculate_button')),
              ),
            ],
            const SizedBox(height: 24),
            if (expectedWage != null) ...[
              Text(
                '${LangService.t('calendar_calc_page.expected_wage')}: ${_format(expectedWage!)}원',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (actualReceived != null)
                Text('${LangService.t('calendar_calc_page.received_amount')}: ${_format(actualReceived!)}원'),
              if (difference != null)
                Text('${LangService.t('calendar_calc_page.difference')}: ${_format(difference!)}원'),
              const SizedBox(height: 12),
              if (isWageDelayed)
                Text(
                  LangService.t('calendar_calc_page.wage_delayed_warning'),
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                )
              else if (actualReceived != null)
                Text(
                  LangService.t('calendar_calc_page.wage_ok_notice'),
                  style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                ),
              if (isBelowMinimum)
                Text(
                  LangService.t('calendar_calc_page.below_minimum_warning'),
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        border: const OutlineInputBorder(),
      ),
    );
  }

  String _format(int value) {
    return value.toString().replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
  }
}
