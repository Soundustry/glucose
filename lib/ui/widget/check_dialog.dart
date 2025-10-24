// check_dialog.dart
import 'package:flutter/material.dart';
import 'package:glucose/model/blood_glucose_item.dart';
import 'package:hexcolor/hexcolor.dart';

import '../../util/etc.dart';

class CheckDialog extends StatefulWidget {
  final List<BloodGlucoseItem> list;
  final Function(List<BloodGlucoseItem>) onDeleteChecks;

  CheckDialog({
    required this.list,
    required this.onDeleteChecks,
  });

  @override
  _CheckDialogState createState() => _CheckDialogState();
}

class _CheckDialogState extends State<CheckDialog> {
  late List<bool> isSelected;

  @override
  void initState() {
    super.initState();
    isSelected = List.generate(widget.list.length, (index) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        "선택 항목 삭제하기",
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24),
      ),
      backgroundColor: Colors.white,
      content: Container(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height / 2,
        child: ListView.builder(
          itemCount: widget.list.length,
          itemBuilder: (context, index) {
            final item = widget.list[index];
            return CheckboxListTile(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Glucose: ${item.glucose}',
                    style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${formatDate(item.date)} ${item.session}회차 (${item.time})',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
              checkColor: Colors.amber,
              activeColor: Colors.black54,
              value: isSelected[index],
              onChanged: (bool? value) {
                setState(() {
                  isSelected[index] = value ?? false;
                });
              },
              contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 4),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text("취소", style: TextStyle(color: Colors.black54, fontSize: 15)),
        ),
        TextButton(
          onPressed: () {
            List<BloodGlucoseItem> selectedItems = widget.list
                .asMap()
                .entries
                .where((entry) => isSelected[entry.key])
                .map((entry) => entry.value)
                .toList();

            if (selectedItems.isNotEmpty) {
              widget.onDeleteChecks(selectedItems);
            }

            Navigator.of(context).pop();
          },
          style: TextButton.styleFrom(
              foregroundColor: HexColor('#444444'),
              backgroundColor: Colors.black87),
          child: Text("삭제", style: TextStyle(color: Colors.amber, fontSize: 15)),
        ),
      ],
    );
  }
}
