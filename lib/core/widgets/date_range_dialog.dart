import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sayısal tarih girişini GG/AA/YYYY biçiminde düzenler.
class DateInputFormatter extends TextInputFormatter {
  const DateInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    var text = newValue.text;
    var offset = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, text.length)
        : text.length;

    // Ayırıcı üzerinde geri silme yapıldığında önceki rakamı da sil.
    if (oldValue.selection.isCollapsed &&
        newValue.selection.isCollapsed &&
        oldValue.text.length == text.length + 1 &&
        oldValue.selection.extentOffset == offset + 1 &&
        offset > 0 &&
        oldValue.text[offset] == '/') {
      text = text.replaceRange(offset - 1, offset, '');
      offset--;
    }

    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 8) return oldValue;
    final digitsBeforeCursor = text
        .substring(0, offset)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;
    final buffer = StringBuffer();
    var cursor = 0;
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 4) buffer.write('/');
      buffer.write(digits[i]);
      if (i < digitsBeforeCursor) cursor = buffer.length;
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

Future<DateTimeRange?> showAppDateRangeDialog({
  required BuildContext context,
  required DateTimeRange initialRange,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDialog<DateTimeRange>(
    context: context,
    builder: (_) => _DateRangeDialog(
      initialRange: initialRange,
      firstDate: DateUtils.dateOnly(firstDate),
      lastDate: DateUtils.dateOnly(lastDate),
    ),
  );
}

class _DateRangeDialog extends StatefulWidget {
  const _DateRangeDialog({
    required this.initialRange,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTimeRange initialRange;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_DateRangeDialog> createState() => _DateRangeDialogState();
}

class _DateRangeDialogState extends State<_DateRangeDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _start;
  late final TextEditingController _end;

  String _format(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year.toString().padLeft(4, '0')}';

  @override
  void initState() {
    super.initState();
    _start = TextEditingController(text: _format(widget.initialRange.start));
    _end = TextEditingController(text: _format(widget.initialRange.end));
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  DateTime? _parse(String text) {
    if (!RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(text)) return null;
    final parts = text.split('/').map(int.parse).toList();
    final date = DateTime(parts[2], parts[1], parts[0]);
    if (date.day != parts[0] ||
        date.month != parts[1] ||
        date.year != parts[2]) {
      return null;
    }
    return date;
  }

  String? _validate(String? text) {
    final date = _parse(text ?? '');
    if (date == null) return 'Geçerli bir tarih girin: GG/AA/YYYY';
    if (date.isBefore(widget.firstDate) || date.isAfter(widget.lastDate)) {
      return '${_format(widget.firstDate)} ile ${_format(widget.lastDate)} arasında bir tarih girin.';
    }
    return null;
  }

  void _apply() {
    if (_form.currentState?.validate() != true) return;
    Navigator.of(
      context,
    ).pop(DateTimeRange(start: _parse(_start.text)!, end: _parse(_end.text)!));
  }

  Future<void> _selectCalendar() async {
    FocusScope.of(context).unfocus();
    final start = _parse(_start.text);
    final end = _parse(_end.text);
    final candidate =
        start != null &&
            end != null &&
            !start.isBefore(widget.firstDate) &&
            !end.isAfter(widget.lastDate) &&
            !end.isBefore(start)
        ? DateTimeRange(start: start, end: end)
        : widget.initialRange;
    final selected = await showDateRangePicker(
      context: context,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      initialDateRange: candidate,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Tarih Aralığını Seçin',
      saveText: 'Uygula',
    );
    if (!mounted || selected == null) return;
    setState(() {
      _start.text = _format(selected.start);
      _end.text = _format(selected.end);
    });
    _form.currentState?.validate();
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required bool isEnd,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: isEnd ? TextInputAction.done : TextInputAction.next,
      inputFormatters: const [DateInputFormatter()],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'GG/AA/YYYY',
        helperText: 'Gün / Ay / Yıl',
      ),
      validator: (value) {
        final error = _validate(value);
        if (error != null) return error;
        if (isEnd) {
          final start = _parse(_start.text);
          final end = _parse(value!);
          if (start != null && end != null && end.isBefore(start)) {
            return 'Bitiş tarihi başlangıçtan önce olamaz.';
          }
        }
        return null;
      },
      onFieldSubmitted: isEnd ? (_) => _apply() : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Özel Tarih Aralığı'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(
                  controller: _start,
                  label: 'Başlangıç Tarihi',
                  isEnd: false,
                ),
                const SizedBox(height: 20),
                _field(controller: _end, label: 'Bitiş Tarihi', isEnd: true),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _selectCalendar,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Takvimden Seç'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('İptal'),
        ),
        TextButton(onPressed: _apply, child: const Text('Uygula')),
      ],
    );
  }
}
