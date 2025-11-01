import 'database.dart';
import '../models/models.dart';
import 'dart:math';

class ConverterService {
  static Future<List<Quantity>> getQuantities() async {
    final db = await ConverterDatabase.database;
    final List<Map<String, dynamic>> maps = await db.query('quantities');

    return maps.map((map) => Quantity.fromMap(map)).toList();
  }

  static Future<List<Measure>> getMeasuresForQuantity(int quantityId) async {
    final db = await ConverterDatabase.database;

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT m.* FROM measures m
      INNER JOIN quantity_measure qm ON m.id = qm.id_measure
      WHERE qm.id_unit = ?
      ORDER BY m.name
    ''', [quantityId]);

    return maps.map((map) => Measure.fromMap(map)).toList();
  }

  static double convertValue(double value, Measure fromMeasure, Measure toMeasure) {
    double valueInSI = _applyConversion(value, fromMeasure.toSI);

    return _applyConversion(valueInSI, toMeasure.fromSI);
  }

  static double _applyConversion(double value, String expression) {
    List<double> numbers = [value];
    List<String> ops = [expression[0]];
    List<String> pows = []; // '4,16' 4 - индекс элемента, 16 - степень

    int i = 1;
    String lastNumber = '';
    bool ifPow = false;

    while (i != expression.length) {
      if (i == expression.length - 1) {
        if (expression[i] != '(' && expression[i] != ')') {
          lastNumber += expression[i];
        }
        if (ifPow) {
          pows.add('${numbers.length - 1},' + lastNumber);
        }
        else {
          numbers.add(double.parse(lastNumber));
        }
      }
      else if (expression[i] == '^') {
        numbers.add(double.parse(lastNumber));
        lastNumber = '';
        ifPow = true;
      }
      else if ((expression[i] == '+' || expression[i] == '-'
      || expression[i] == '*' || expression[i] == '/')) {
        if (ifPow) {
          if (lastNumber == '' && expression[i] == '-') {
            lastNumber += '-';
          }
          else {
            pows.add('${numbers.length - 1},' + lastNumber);
            ops.add(expression[i]);
            ifPow = false;
            lastNumber = '';
          }
        }
        else {
          numbers.add(double.parse(lastNumber));
          ops.add(expression[i]);
          ifPow = false;
          lastNumber = '';
        }
      }
      else if (expression[i] != '(' && expression[i] != ')') {
        lastNumber += expression[i];
      }
      i++;
    }

    while(pows.isNotEmpty) {
      String powNumber = pows[0];
      List<String> parts = powNumber.split(',');
      int index = int.parse(parts[0]);
      double number = double.parse(parts[1]);
      numbers[index] = pow(numbers[index], number).toDouble();
      pows.removeAt(0);
    }

    void eval(String op) {
      int index = ops.indexOf(op);
      switch(op) {
        case '*':
          numbers[index] = numbers[index] * numbers[index + 1];
          break;
        case '/':
          numbers[index] = numbers[index] / numbers[index + 1];
          break;
        case '+':
          numbers[index] = numbers[index] + numbers[index + 1];
          break;
        case '-':
          numbers[index] = numbers[index] - numbers[index + 1];
          break;
      }
      ops.removeAt(index);
      numbers.removeAt(index + 1);
    }

    while(ops.isNotEmpty) {
      if (ops.contains('/')) {
        eval('/');
      }
      else if (ops.contains('*')) {
        eval('*');
      }
      else if (ops.contains('+')) {
        eval('+');
      }
      else if (ops.contains('-')) {
        eval('-');
      }
    }
    return numbers[0];
  }
}