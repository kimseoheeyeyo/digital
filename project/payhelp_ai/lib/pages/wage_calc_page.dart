import 'package:flutter/material.dart';
import 'monthly_calc_page.dart';
import 'calendar_calc_page.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart';

class WageCalcPage extends StatefulWidget {
  const WageCalcPage({super.key});

  @override
  State<WageCalcPage> createState() => _WageCalcPageState();
}

class _WageCalcPageState extends State<WageCalcPage> {
  String? selectedMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LangService.t('wage_calc_page.title'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LangService.t('wage_calc_page.select_method_prompt'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildOptionButton(
              icon: '📅',
              title: LangService.t('wage_calc_page.calendar_mode_title'),
              subtitle: 'Select working days to calculate',
              mode: 'calendar',
            ),
            const SizedBox(height: 12),
            _buildOptionButton(
              icon: '💼',
              title: LangService.t('wage_calc_page.monthly_mode_title'),
              subtitle: 'Monthly/Weekly wage (fixed hours)',
              mode: 'monthly',
            ),
            const SizedBox(height: 36),
            const Divider(),
            const SizedBox(height: 24),
            _buildExplanation(
              icon: '📌',
              title: LangService.t('wage_calc_page.calendar_ex_title'),
              description: LangService.t('wage_calc_page.calendar_ex_desc'),
              eng: 'Recommended if working hours vary each day.',
            ),
            const SizedBox(height: 20),
            _buildExplanation(
              icon: '💼',
              title: LangService.t('wage_calc_page.monthly_ex_title'),
              description: LangService.t('wage_calc_page.monthly_ex_desc'),
              eng: 'Recommended if working hours are fixed and regular.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton({
    required String icon,
    required String title,
    required String subtitle,
    required String mode,
  }) {
    final isSelected = selectedMode == mode;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMode = mode;
        });

        if (mode == 'monthly') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MonthlyCalcPage(),
            ),
          );
        } else if (mode == 'calendar') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CalendarCalcPage(),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepPurple[50] : Colors.grey[100],
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? Colors.deepPurple : Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExplanation({
    required String icon,
    required String title,
    required String description,
    required String eng,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$icon ', style: const TextStyle(fontSize: 16)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                eng,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}