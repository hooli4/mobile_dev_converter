import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../database/converter_service.dart';
import '../models/models.dart';
import 'category_converter_screen.dart';

class ConverterMainScreen extends StatefulWidget {
  @override
  _ConverterMainScreenState createState() => _ConverterMainScreenState();
}

class _ConverterMainScreenState extends State<ConverterMainScreen> {
  List<ConversionCategory> allCategories = [];
  List<ConversionCategory> filteredCategories = [];
  TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  int _searchKey = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCategoriesFromDatabase();
    _searchController.addListener(_onSearchChanged);
  }

  Future<void> _loadCategoriesFromDatabase() async {
    try {

      final quantities = await ConverterService.getQuantities();

      setState(() {
        allCategories = quantities.map((quantity) {
          return ConversionCategory(
            id: quantity.id,
            name: quantity.name,
            filename: quantity.filename,
          );
        }).toList();

        filteredCategories = List.from(allCategories);
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();

    setState(() {
      _isSearching = query.isNotEmpty;

      if (query.isEmpty) {
        filteredCategories = List.from(allCategories);
      } else {
        filteredCategories = allCategories.where((category) {
          return category.name.toLowerCase().contains(query.toLowerCase());
        }).toList();

        filteredCategories.sort((a, b) {
          final aName = a.name.toLowerCase();
          final bName = b.name.toLowerCase();
          final queryLower = query.toLowerCase();

          final aStartsWith = aName.startsWith(queryLower);
          final bStartsWith = bName.startsWith(queryLower);

          if (aStartsWith && !bStartsWith) return -1;
          if (!aStartsWith && bStartsWith) return 1;
          return aName.compareTo(bName);
        });
      }

      _searchKey++;
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      filteredCategories = List.from(allCategories);
      _isSearching = false;
      _searchKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    final horizontalPadding = screenWidth * 0.07;
    final gridWidth = screenWidth - (horizontalPadding * 2);
    final iconSpacing = screenWidth * 0.04;
    final iconWidth = (gridWidth - iconSpacing) / 2;

    return Scaffold(
      backgroundColor: Color(0xFFE3E3E3),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 89,
            color: Color(0xFF0095FF),
            child: Center(
              child: Text(
                'Конвертер',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              color: Color(0xFFE3E3E3),
              child: Stack(
                children: [
                  Positioned(
                    left: horizontalPadding,
                    top: 29,
                    child: Container(
                      width: gridWidth,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(0xFFF6F6F6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 6,
                            top: 5,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: Color(0xFFE3E3E3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/icons/search.svg',
                                  width: 20,
                                  height: 20,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 46,
                            right: _isSearching ? 40 : 10,
                            top: 0,
                            bottom: 5,
                            child: TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: 'Поиск...',
                                hintStyle: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.only(bottom: 2),
                              ),
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              cursorColor: Color(0xFF0095FF),
                              onChanged: (value) {
                                _onSearchChanged();
                              },
                            ),
                          ),
                          if (_isSearching)
                            Positioned(
                              right: 5,
                              top: 5,
                              child: GestureDetector(
                                onTap: _clearSearch,
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Color(0xFFE3E3E3),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      'assets/icons/search_clear.svg',
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  Positioned(
                    left: horizontalPadding,
                    top: 118,
                    right: horizontalPadding,
                    bottom: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _isLoading
                              ? _buildLoadingState()
                              : AnimatedSwitcher(
                            duration: Duration(milliseconds: 300),
                            child: _buildContent(iconWidth, iconSpacing),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Color(0xFF0095FF),
          ),
          SizedBox(height: 16),
          Text(
            'Загрузка данных...',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(double iconWidth, double iconSpacing) {
    return KeyedSubtree(
      key: ValueKey(_searchKey),
      child: filteredCategories.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
        child: _buildIconsGrid(iconWidth, iconSpacing),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'Ничего не найдено',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Попробуйте изменить запрос',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _clearSearch,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF0095FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Показать все',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconsGrid(double iconWidth, double iconSpacing) {
    List<List<ConversionCategory>> rows = [];
    for (int i = 0; i < filteredCategories.length; i += 2) {
      if (i + 1 < filteredCategories.length) {
        rows.add([filteredCategories[i], filteredCategories[i + 1]]);
      } else {
        rows.add([filteredCategories[i]]);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows.asMap().entries.map((entry) {
        int rowIndex = entry.key;
        List<ConversionCategory> rowCategories = entry.value;

        return AnimatedContainer(
          duration: Duration(milliseconds: 200 + rowIndex * 100),
          margin: EdgeInsets.only(bottom: 12),
          height: 173,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (rowCategories.length >= 1)
                _buildCategoryIcon(rowCategories[0], iconWidth, rowIndex * 2),
              if (rowCategories.length >= 2)
                SizedBox(width: iconSpacing),
              if (rowCategories.length >= 2)
                _buildCategoryIcon(rowCategories[1], iconWidth, rowIndex * 2 + 1),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryIcon(ConversionCategory category, double iconWidth, int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + index * 50),
      curve: Curves.easeInOut,
      width: iconWidth,
      height: 173,
      child: GestureDetector(
        onTap: () {
          _navigateToConverter(category);
        },
        child: Stack(
          children: [
            Container(
              width: iconWidth,
              height: 173,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Color(0xFF0095FF),
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    child: SvgPicture.asset(
                      'assets/icons/' + category.filename + '.svg',
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
            Positioned(
              left: 0,
              bottom: 0,
              child: Container(
                width: iconWidth,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(0xFF0095FF),
                  border: Border.all(
                    color: Color(0xFF0095FF),
                    width: 3,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      category.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToConverter(ConversionCategory category) {
    Navigator.push(context, MaterialPageRoute(
        builder: (_) => CategoryConverterScreen(category)
    ));
  }
}