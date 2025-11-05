import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class ConverterDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) {
      final databasePath = await getDatabasesPath();
      final databaseName = 'converter.db';
      final full_path = join(databasePath, databaseName);
      await deleteDatabase(full_path);
    }
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'converter.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE quantities(
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL UNIQUE,
            filename TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE measures(
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            short_name TEXT NOT NULL,
            to_SI TEXT NOT NULL,
            from_SI TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE quantity_measure(
            id_unit INTEGER,
            id_measure INTEGER,
            PRIMARY KEY (id_unit, id_measure),
            FOREIGN KEY (id_unit) REFERENCES quantities (id),
            FOREIGN KEY (id_measure) REFERENCES measures (id)
          )
        ''');

        await _populateInitialData(db);
      },
    );
  }

  static Future<void> _populateInitialData(Database db) async {
    final quantities = [
      {'id': 1, 'name': 'Масса', 'filename': 'weight'},
      {'id': 2, 'name': 'Энергия', 'filename': 'energy'},
      {'id': 3, 'name': 'Температура', 'filename': 'temperature'},
      {'id': 4, 'name': 'Валюта', 'filename': 'currency'},
      {'id': 5, 'name': 'Длина', 'filename': 'distance'},
      {'id': 6, 'name': 'Давление', 'filename': 'pressure'},
    ];

    for (final quantity in quantities) {
      await db.insert('quantities', quantity);
    }

    final measures = [
      {'id': 1, 'name': 'метр', 'short_name': 'м', 'to_SI': '*1', 'from_SI': '/1'},
      {'id': 2, 'name': 'километр', 'short_name': 'км', 'to_SI': '*1000', 'from_SI': '/1000'},
      {'id': 3, 'name': 'миля', 'short_name': 'миля', 'to_SI': '*1609.344', 'from_SI': '/1609.344'},
      {'id': 4, 'name': 'сантиметр', 'short_name': 'см', 'to_SI': '/100', 'from_SI': '*100'},
      {'id': 5, 'name': 'миллиметр', 'short_name': 'мм', 'to_SI': '/1000', 'from_SI': '*1000'},
      {'id': 27, 'name': 'дюйм', 'short_name': 'дюйм', 'to_SI': '/39.3701', 'from_SI': '*39.3701'},

      {'id': 6, 'name': 'джоуль', 'short_name': 'дж', 'to_SI': '*1', 'from_SI': '/1'},
      {'id': 7, 'name': 'калорий', 'short_name': 'кал', 'to_SI': '*4.1868', 'from_SI': '/4.1868'},
      {'id': 8, 'name': 'киловатт в час', 'short_name': 'кВт*ч', 'to_SI': '*3.6*10^(6)', 'from_SI': '/3.6*10^(-6)'},
      {'id': 9, 'name': 'электрон-вольт', 'short_name': 'эВ', 'to_SI': '*1.602*10^(-19)', 'from_SI': '/1.602*10^(19)'},
      {'id': 10, 'name': 'эрг', 'short_name': 'эрг', 'to_SI': '*10^(-7)', 'from_SI': '*10^(7)'},
      {'id': 11, 'name': 'килоджоуль', 'short_name': 'кДж', 'to_SI': '*1000', 'from_SI': '/1000'},

      {'id': 12, 'name': 'килограмм', 'short_name': 'кг', 'to_SI': '*1', 'from_SI': '/1'},
      {'id': 13, 'name': 'грамм', 'short_name': 'г', 'to_SI': '/1000', 'from_SI': '*1000'},
      {'id': 14, 'name': 'центнер', 'short_name': 'ц', 'to_SI': '*100', 'from_SI': '/100'},
      {'id': 15, 'name': 'миллиграмм', 'short_name': 'мг', 'to_SI': '*10^(-6)', 'from_SI': '*10^(6)'},
      {'id': 16, 'name': 'тонн', 'short_name': 'т', 'to_SI': '*1000', 'from_SI': '/1000'},
      {'id': 17, 'name': 'пуд', 'short_name': 'пуд', 'to_SI': '*16.3804964', 'from_SI': '/16.3804964'},

      {'id': 18, 'name': 'паскаль', 'short_name': 'Па', 'to_SI': '*1', 'from_SI': '/1'},
      {'id': 19, 'name': 'бар', 'short_name': 'бар', 'to_SI': '*10^(5)', 'from_SI': '*10^(-5)'},
      {'id': 20, 'name': 'атмосфера', 'short_name': 'атм', 'to_SI': '*101325', 'from_SI': '/101325'},
      {'id': 21, 'name': 'миллиметры ртутного столба', 'short_name': 'мм рт. ст.', 'to_SI': '*133.322', 'from_SI': '/133.322'},
      {'id': 22, 'name': 'килопаскаль', 'short_name': 'кПа', 'to_SI': '*1000', 'from_SI': '/1000'},

      {'id': 23, 'name': 'градусы Цельсия', 'short_name': '°С', 'to_SI': '+0', 'from_SI': '-0'},
      {'id': 24, 'name': 'кельвин', 'short_name': 'К', 'to_SI': '-273.15', 'from_SI': '+273.15'},
      {'id': 25, 'name': 'фаренгейт', 'short_name': '°Ф', 'to_SI': '*5/9-32*5/9', 'from_SI': '*1.8+32'},
      {'id': 26, 'name': 'градусы Ньютона', 'short_name': '°Н', 'to_SI': '*100/33', 'from_SI': '*0.33'},
    ];

    for (final measure in measures) {
      await db.insert('measures', measure);
    }

    final quantityMeasureRelations = [
      {'id_unit': 5, 'id_measure': 1},
      {'id_unit': 5, 'id_measure': 2},
      {'id_unit': 5, 'id_measure': 3},
      {'id_unit': 5, 'id_measure': 4},
      {'id_unit': 5, 'id_measure': 5},
      {'id_unit': 5, 'id_measure': 27},

      {'id_unit': 2, 'id_measure': 6},
      {'id_unit': 2, 'id_measure': 7},
      {'id_unit': 2, 'id_measure': 8},
      {'id_unit': 2, 'id_measure': 9},
      {'id_unit': 2, 'id_measure': 10},
      {'id_unit': 2, 'id_measure': 11},

      {'id_unit': 1, 'id_measure': 12},
      {'id_unit': 1, 'id_measure': 13},
      {'id_unit': 1, 'id_measure': 14},
      {'id_unit': 1, 'id_measure': 15},
      {'id_unit': 1, 'id_measure': 16},
      {'id_unit': 1, 'id_measure': 17},

      {'id_unit': 6, 'id_measure': 18},
      {'id_unit': 6, 'id_measure': 19},
      {'id_unit': 6, 'id_measure': 20},
      {'id_unit': 6, 'id_measure': 21},
      {'id_unit': 6, 'id_measure': 22},

      {'id_unit': 3, 'id_measure': 23},
      {'id_unit': 3, 'id_measure': 24},
      {'id_unit': 3, 'id_measure': 25},
      {'id_unit': 3, 'id_measure': 26},
    ];

    for (final relation in quantityMeasureRelations) {
      await db.insert('quantity_measure', relation);
    }
  }

  Future<void> deleteDatabases() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'converter.db');

    try {
      await deleteDatabase(path);
      print('База данных успешно удалена');
    } catch (e) {
      print('Ошибка при удалении БД: $e');
    }
  }
}