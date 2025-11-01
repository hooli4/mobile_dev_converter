import 'package:flutter/material.dart';
import '../models/models.dart';
import '../database/converter_service.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CategoryConverterScreen extends StatefulWidget {
  final ConversionCategory category;

  const CategoryConverterScreen(
    this.category,
  );

  @override
  _CategoryConverterScreenState createState() => _CategoryConverterScreenState();
}

class _CategoryConverterScreenState extends State<CategoryConverterScreen> {
  String _inputValue = '0';
  String _selectedUnit = '';
  bool _showKeyboard = false;
  List<Measure> _units = [];
  List<Map<String, String>> _convertedValues = [];

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    try {
      final units = await ConverterService.getMeasuresForQuantity(widget.category.id);

      setState(() {
        _units = units;
        if (_units.isNotEmpty) {
          _selectedUnit = _units.first.shortName;
          _calculateConversions();
        }
      });
    } catch (e) {
    }
  }

  void _calculateConversions() {
    if (_units.isEmpty || _selectedUnit.isEmpty) return;

    setState(() {
      _convertedValues.clear();

      final inputValue = double.tryParse(_inputValue) ?? 0;
      final selectedUnit = _getUnitByShortName(_selectedUnit);

      if (selectedUnit != null) {
        for (var unit in _units) {
          final convertedValue = ConverterService.convertValue(inputValue, selectedUnit, unit);

          _convertedValues.add({
            'value': _formatValue(convertedValue),
            'shortName': unit.shortName,
            'fullName': unit.name,
          });
        }
      }
    });
  }

  Measure? _getUnitByShortName(String shortName) {
    return _units.firstWhere((unit) => unit.shortName == shortName);
  }

  String _formatValue(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(4).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  void _onNumberPressed(String number) {
    setState(() {
      if (_inputValue == '0') {
        _inputValue = number;
      } else {
        _inputValue += number;
      }
    });
    _calculateConversions();
  }

  void _onDecimalPressed() {
    if (!_inputValue.contains('.')) {
      setState(() {
        _inputValue += '.';
      });
    }
  }

  void _onBackspacePressed() {
    if (_inputValue.length > 1) {
      setState(() {
        _inputValue = _inputValue.substring(0, _inputValue.length - 1);
      });
    } else {
      setState(() {
        _inputValue = '0';
      });
    }
    _calculateConversions();
  }

  void _onClearPressed() {
    setState(() {
      _inputValue = '0';
    });
    _calculateConversions();
  }

  void _onOkPressed() {
    setState(() {
      _showKeyboard = false;
    });
  }

  void _onMinusPressed() {
    if (_inputValue.startsWith('-')) {
      setState(() {
        _inputValue = _inputValue.substring(1);
      });
    } else {
      setState(() {
        _inputValue = '-$_inputValue';
      });
    }
    _calculateConversions();
  }

  Widget _buildBackspaceButton() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        borderRadius: const BorderRadius.only(bottomRight: Radius.circular(10)),
      ),
      child: TextButton(
        onPressed: _onBackspacePressed,
        child: SvgPicture.asset(
          'assets/icons/back.svg',
          width: 35,
          height: 24,
        ),
      ),
    );
  }

  Widget _buildNumberButton(String text, {bool isSpecial = false}) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        borderRadius: _getButtonBorderRadius(text),
      ),
      child: TextButton(
        onPressed: () {
          if (text == '.') {
            _onDecimalPressed();
          } else if (text == 'AC') {
            _onClearPressed();
          } else if (text == '←') {
            _onBackspacePressed();
          } else if (text == '-') {
            _onMinusPressed();
          } else if (text == 'OK') {
            _onOkPressed();
          } else {
            _onNumberPressed(text);
          }
        },
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  BorderRadius _getButtonBorderRadius(String text) {
    switch (text) {
      case '7':
        return const BorderRadius.only(topLeft: Radius.circular(10));
      case '9':
        return const BorderRadius.only(topRight: Radius.circular(10));
      case '-':
        return const BorderRadius.only(bottomLeft: Radius.circular(10));
      case '.':
        return const BorderRadius.only(bottomRight: Radius.circular(10));
      case 'OK':
        return const BorderRadius.only(topRight: Radius.circular(10));
      default:
        return BorderRadius.zero;
    }
  }

  Widget _buildKeyboard() {
    if (!_showKeyboard) return const SizedBox.shrink();

    return Positioned(
      bottom: 0,
      left: 20,
      right: 20,
      child: Container(
        width: 372,
        height: 362,
        decoration: BoxDecoration(
          color: const Color(0xFFAFAFAF),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 31,
              top: 24,
              child: Container(
                width: 310,
                height: 313,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildNumberButton('7'),
                        _buildNumberButton('8'),
                        _buildNumberButton('9'),
                        _buildNumberButton('OK'),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildNumberButton('4'),
                        _buildNumberButton('5'),
                        _buildNumberButton('6'),
                        _buildNumberButton('AC'),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildNumberButton('1'),
                        _buildNumberButton('2'),
                        _buildNumberButton('3'),
                        _buildBackspaceButton(),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildNumberButton('-'),
                        _buildNumberButton('0'),
                        _buildNumberButton('.'),
                        const SizedBox(width: 70),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3E3E3),
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                width: 412,
                height: 89,
                decoration: const BoxDecoration(
                  color: Color(0xFF0095FF),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 16,
                      top: 20,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        child: Container(
                          width: 56,
                          height: 56,
                          child: SvgPicture.asset(
                            'assets/icons/back_page.svg',
                            width: 56,
                            height: 56,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 34,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Text(
                          widget.category.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 16,
                      top: 14,
                      child: Container(
                        width: 60,
                        height: 60,
                        child: SvgPicture.asset(
                          'assets/icons/${widget.category.filename}.svg',
                          width: 60,
                          height: 60,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: 412,
                  height: 828,
                  color: const Color(0xFFE3E3E3),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showKeyboard = true;
                                });
                              },
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F6F6),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _inputValue,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: GestureDetector(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Выберите единицу'),
                                    content: Container(
                                      width: double.maxFinite,
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: _units.length,
                                        itemBuilder: (context, index) => ListTile(
                                          title: Text(_units[index].name),
                                          subtitle: Text(_units[index].shortName),
                                          onTap: () {
                                            setState(() {
                                              _selectedUnit = _units[index].shortName;
                                            });
                                            _calculateConversions();
                                            Navigator.pop(context);
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF6F6F6),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _selectedUnit,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Expanded(
                        child: Container(
                          width: 369,
                          child: _units.isEmpty
                              ? Center(
                            child: Text(
                              'Загрузка единиц измерения...',
                              style: TextStyle(
                                color: Color(0xFF005DA0),
                                fontSize: 18,
                              ),
                            ),
                          )
                              : ListView.separated(
                            itemCount: _convertedValues.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 30),
                            itemBuilder: (context, index) {
                              final item = _convertedValues[index];
                              return Container(
                                height: 74,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 137,
                                      height: 74,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD7D7D7),
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(10),
                                          bottomLeft: Radius.circular(10),
                                        ),
                                        border: Border(
                                          right: BorderSide(
                                            color: const Color(0xFFE3E3E3),
                                            width: 4,
                                          ),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          item['value']!,
                                          style: const TextStyle(
                                            color: Color(0xFF005DA0),
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 96,
                                      height: 74,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD7D7D7),
                                        border: Border(
                                          right: BorderSide(
                                            color: const Color(0xFFE3E3E3),
                                            width: 4,
                                          ),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          item['shortName']!,
                                          style: const TextStyle(
                                            color: Color(0xFF005DA0),
                                            fontSize: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 128,
                                      height: 74,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFD7D7D7),
                                        borderRadius: const BorderRadius.only(
                                          topRight: Radius.circular(10),
                                          bottomRight: Radius.circular(10),
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          item['fullName']!,
                                          style: const TextStyle(
                                            color: Color(0xFF005DA0),
                                            fontSize: 20,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildKeyboard(),
        ],
      ),
    );
  }
}