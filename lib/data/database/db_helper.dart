import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Central SQLite database access point.
///
/// Tables:
///   admins        - admin login accounts
///   products      - food/drink catalog
///   orders        - placed customer orders
///   notifications - admin/customer notification feed
///
/// A single default admin account is seeded on first run:
///   email:    admin@joremanfood.com
///   password: admin123
class DBHelper {
  DBHelper._internal();
  static final DBHelper instance = DBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'joreman_food.db');

    return openDatabase(
      path,
      version: 7,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.update(
        'products',
        {'imagePath': _imageUrl('burger')},
        where: 'category = ? AND imagePath IS NULL',
        whereArgs: ['Burger'],
      );
      await db.update(
        'products',
        {'imagePath': _imageUrl('drink')},
        where: 'category = ? AND imagePath IS NULL',
        whereArgs: ['Drink'],
      );
      await db.update(
        'products',
        {'imagePath': _imageUrl('donut')},
        where: 'category = ? AND imagePath IS NULL',
        whereArgs: ['Donut'],
      );
      await db.update(
        'products',
        {'imagePath': _imageUrl('pizza')},
        where: 'category = ? AND imagePath IS NULL',
        whereArgs: ['Pizza'],
      );
    }
    if (oldVersion < 3) {
      await db.update(
        'products',
        {
          'description':
              'Burger klasik dengan patty gurih, sayuran segar, dan saus spesial.'
        },
        where: 'name = ?',
        whereArgs: ['Classic Burger'],
      );
      await db.update(
        'products',
        {'description': 'Dua patty sapi dengan keju cheddar dan selada segar.'},
        where: 'name = ?',
        whereArgs: ['Jumbo Beef Burger'],
      );
      await db.update(
        'products',
        {'description': 'Cola dingin dalam kemasan 330 ml.'},
        where: 'name = ?',
        whereArgs: ['Cola'],
      );
      await db.update(
        'products',
        {'description': 'Kotak berisi 6 donat dengan aneka topping.'},
        where: 'name = ?',
        whereArgs: ['Donut Box'],
      );
      await db.update(
        'notifications',
        {
          'title': 'Selamat datang di Joreman Food!',
          'message': 'Jelajahi menu dan buat pesanan pertama Anda.',
        },
        where: 'title = ?',
        whereArgs: ['Welcome to Joreman Food!'],
      );
    }
    if (oldVersion < 4) {
      await db.execute(
          'ALTER TABLE orders ADD COLUMN isSeen INTEGER NOT NULL DEFAULT 0');
      await db.execute(
          "ALTER TABLE notifications ADD COLUMN type TEXT NOT NULL DEFAULT 'general'");
    }
    if (oldVersion < 5) {
      await _seedProducts(db);
      await db.update(
        'products',
        {'imagePath': _imageUrl('burger_complete')},
        where: 'name = ?',
        whereArgs: ['Jumbo Beef Burger'],
      );
    }
    if (oldVersion < 6) {
      await db.execute('ALTER TABLE products ADD COLUMN discount REAL');
    }
    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE discount_banners (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          category TEXT NOT NULL,
          minimumQuantity INTEGER NOT NULL,
          percentage REAL NOT NULL,
          imagePath TEXT,
          startAt TEXT NOT NULL,
          endAt TEXT NOT NULL,
          isActive INTEGER NOT NULL DEFAULT 1
        )
      ''');
    }
  }

  String _imageUrl(String type) {
    const urls = {
      'burger':
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=900&q=85',
      'burger_complete':
          'https://images.unsplash.com/photo-1550547660-d9450f859349?w=900&q=85',
      'pizza':
          'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=900&q=85',
      'donut':
          'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=900&q=85',
      'drink':
          'https://images.unsplash.com/photo-1629203849820-fdd70d49c38e?w=900&q=85',
      'drink_complete':
          'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=900&q=85',
      'pizza_complete':
          'https://images.unsplash.com/photo-1579751626657-72bc17010498?w=900&q=85',
      'nasi_goreng':
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=900&q=85',
      'nasi_goreng_complete':
          'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=900&q=85',
      'mie_goreng':
          'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=900&q=85',
      'mie_goreng_complete':
          'https://images.unsplash.com/photo-1552611052-33e04de081de?w=900&q=85',
      'ayam':
          'https://images.unsplash.com/photo-1532550907401-a500c9a57435?w=900&q=85',
      'ayam_complete':
          'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?w=900&q=85',
      'sate':
          'https://images.unsplash.com/photo-1529563021893-cc83c992d75d?w=900&q=85',
      'sate_complete':
          'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=900&q=85',
      'seafood':
          'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=900&q=85',
      'seafood_complete':
          'https://images.unsplash.com/photo-1534080564583-6be75777b70a?w=900&q=85',
      'sup':
          'https://images.unsplash.com/photo-1547592180-85f173990554?w=900&q=85',
      'sup_complete':
          'https://images.unsplash.com/photo-1603105037880-880cd4edfb0d?w=900&q=85',
      'snack':
          'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=900&q=85',
      'snack_complete':
          'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=900&q=85',
      'dessert':
          'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=900&q=85',
      'dessert_complete':
          'https://images.unsplash.com/photo-1565958011703-44f9829ba187?w=900&q=85',
      'coffee_tea':
          'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=900&q=85',
      'coffee_tea_complete':
          'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=900&q=85',
    };
    return urls[type] ?? urls['burger']!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        passwordHash TEXT NOT NULL,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        rating REAL NOT NULL DEFAULT 4.5,
        calories INTEGER NOT NULL DEFAULT 300,
        prepTimeMinutes INTEGER NOT NULL DEFAULT 15,
        imagePath TEXT,
        isOffer INTEGER NOT NULL DEFAULT 0,
        discount REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerName TEXT NOT NULL,
        tableNumber TEXT NOT NULL,
        paymentMethod TEXT NOT NULL,
        total REAL NOT NULL,
        status TEXT NOT NULL,
        itemsJson TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        rating INTEGER,
        isSeen INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isRead INTEGER NOT NULL DEFAULT 0,
        type TEXT NOT NULL DEFAULT 'general'
      )
    ''');

    await db.execute('''
      CREATE TABLE discount_banners (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        minimumQuantity INTEGER NOT NULL,
        percentage REAL NOT NULL,
        imagePath TEXT,
        startAt TEXT NOT NULL,
        endAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await _seed(db);
  }

  String hashPassword(String raw) =>
      sha256.convert(utf8.encode(raw)).toString();

  Future<void> _seed(Database db) async {
    // Default admin account -----------------------------------------------
    await db.insert('admins', {
      'email': 'admin@joremanfood.com',
      'passwordHash': hashPassword('admin123'),
      'name': 'Joreman Admin',
    });

    await _seedProducts(db);

    await db.insert('notifications', {
      'title': 'Selamat datang di Joreman Food!',
      'message': 'Jelajahi menu dan buat pesanan pertama Anda.',
      'type': 'welcome',
      'createdAt': DateTime.now().toIso8601String(),
      'isRead': 0,
    });
  }

  Future<void> _seedProducts(Database db) async {
    final sampleProducts = <Map<String, dynamic>>[
      {
        'name': 'Classic Burger',
        'description':
            'Burger klasik dengan patty gurih, sayuran segar, dan saus spesial.',
        'price': 50000.0,
        'category': 'Burger',
        'stock': 30,
        'rating': 4.7,
        'calories': 300,
        'prepTimeMinutes': 15,
        'imagePath': _imageUrl('burger'),
        'isOffer': 1,
      },
      {
        'name': 'Jumbo Beef Burger',
        'description': 'Dua patty sapi dengan keju cheddar dan selada segar.',
        'price': 70000.0,
        'category': 'Burger',
        'stock': 20,
        'rating': 4.6,
        'calories': 450,
        'prepTimeMinutes': 18,
        'imagePath': _imageUrl('burger'),
        'isOffer': 0,
      },
      {
        'name': 'Pizza Margherita',
        'description':
            'Pizza sederhana dengan saus tomat, mozzarella, dan basil.',
        'price': 55000.0,
        'category': 'Pizza',
        'stock': 25,
        'rating': 4.6,
        'calories': 420,
        'prepTimeMinutes': 20,
        'imagePath': _imageUrl('pizza'),
        'isOffer': 0,
      },
      {
        'name': 'Pizza Beef Complete',
        'description':
            'Pizza komplet dengan daging sapi, jamur, paprika, dan keju ekstra.',
        'price': 85000.0,
        'category': 'Pizza',
        'stock': 18,
        'rating': 4.8,
        'calories': 680,
        'prepTimeMinutes': 25,
        'imagePath': _imageUrl('pizza_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Cola',
        'description': 'Cola dingin dalam kemasan 330 ml.',
        'price': 10000.0,
        'category': 'Drink',
        'stock': 100,
        'rating': 4.4,
        'calories': 140,
        'prepTimeMinutes': 1,
        'imagePath': _imageUrl('drink'),
        'isOffer': 1,
      },
      {
        'name': 'Es Teh Manis',
        'description': 'Teh manis dingin yang menyegarkan.',
        'price': 8000.0,
        'category': 'Drink',
        'stock': 80,
        'rating': 4.5,
        'calories': 90,
        'prepTimeMinutes': 3,
        'imagePath': _imageUrl('drink_complete'),
        'isOffer': 0,
      },
      {
        'name': 'Donut Box',
        'description': 'Kotak berisi 6 donat dengan aneka topping.',
        'price': 90000.0,
        'category': 'Donut',
        'stock': 15,
        'rating': 4.5,
        'calories': 250,
        'prepTimeMinutes': 5,
        'imagePath': _imageUrl('donut'),
        'isOffer': 0,
      },
      {
        'name': 'Donat Cokelat',
        'description': 'Donat lembut dengan lapisan cokelat manis.',
        'price': 12000.0,
        'category': 'Donut',
        'stock': 40,
        'rating': 4.5,
        'calories': 280,
        'prepTimeMinutes': 5,
        'imagePath': _imageUrl('dessert'),
        'isOffer': 0,
      },
      {
        'name': 'Nasi Goreng Spesial',
        'description': 'Nasi goreng gurih dengan telur dan sayuran segar.',
        'price': 28000.0,
        'category': 'Nasi Goreng',
        'stock': 30,
        'rating': 4.6,
        'calories': 520,
        'prepTimeMinutes': 15,
        'imagePath': _imageUrl('nasi_goreng'),
        'isOffer': 0,
      },
      {
        'name': 'Nasi Goreng Komplet',
        'description':
            'Nasi goreng dengan ayam, telur, sosis, kerupuk, dan acar.',
        'price': 42000.0,
        'category': 'Nasi Goreng',
        'stock': 24,
        'rating': 4.8,
        'calories': 720,
        'prepTimeMinutes': 18,
        'imagePath': _imageUrl('nasi_goreng_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Mie Goreng Biasa',
        'description': 'Mie goreng dengan sayuran, telur, dan bumbu gurih.',
        'price': 25000.0,
        'category': 'Mie Goreng',
        'stock': 30,
        'rating': 4.5,
        'calories': 480,
        'prepTimeMinutes': 12,
        'imagePath': _imageUrl('mie_goreng'),
        'isOffer': 0,
      },
      {
        'name': 'Mie Goreng Komplet',
        'description':
            'Mie goreng lengkap dengan ayam, telur, bakso, dan sayuran.',
        'price': 40000.0,
        'category': 'Mie Goreng',
        'stock': 22,
        'rating': 4.8,
        'calories': 680,
        'prepTimeMinutes': 16,
        'imagePath': _imageUrl('mie_goreng_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Ayam Goreng Biasa',
        'description': 'Ayam goreng renyah dengan sambal dan lalapan.',
        'price': 26000.0,
        'category': 'Ayam',
        'stock': 28,
        'rating': 4.6,
        'calories': 560,
        'prepTimeMinutes': 15,
        'imagePath': _imageUrl('ayam'),
        'isOffer': 0,
      },
      {
        'name': 'Ayam Komplet',
        'description':
            'Ayam goreng lengkap dengan nasi, tahu, tempe, sambal, dan lalapan.',
        'price': 45000.0,
        'category': 'Ayam',
        'stock': 20,
        'rating': 4.8,
        'calories': 780,
        'prepTimeMinutes': 20,
        'imagePath': _imageUrl('ayam_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Sate Ayam Biasa',
        'description': 'Sepuluh tusuk sate ayam dengan bumbu kacang khas.',
        'price': 30000.0,
        'category': 'Sate',
        'stock': 25,
        'rating': 4.6,
        'calories': 430,
        'prepTimeMinutes': 15,
        'imagePath': _imageUrl('sate'),
        'isOffer': 0,
      },
      {
        'name': 'Sate Komplet',
        'description':
            'Sate ayam komplet dengan lontong, bumbu kacang, dan acar.',
        'price': 48000.0,
        'category': 'Sate',
        'stock': 18,
        'rating': 4.8,
        'calories': 650,
        'prepTimeMinutes': 18,
        'imagePath': _imageUrl('sate_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Seafood Bakar',
        'description': 'Aneka seafood bakar dengan saus mentega gurih.',
        'price': 55000.0,
        'category': 'Seafood',
        'stock': 16,
        'rating': 4.6,
        'calories': 460,
        'prepTimeMinutes': 22,
        'imagePath': _imageUrl('seafood'),
        'isOffer': 0,
      },
      {
        'name': 'Seafood Komplet',
        'description':
            'Paket seafood komplet dengan udang, cumi, ikan, nasi, dan sayuran.',
        'price': 95000.0,
        'category': 'Seafood',
        'stock': 12,
        'rating': 4.9,
        'calories': 820,
        'prepTimeMinutes': 28,
        'imagePath': _imageUrl('seafood_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Sup Ayam Bening',
        'description':
            'Sup ayam hangat dengan wortel, kentang, dan daun bawang.',
        'price': 22000.0,
        'category': 'Sup',
        'stock': 20,
        'rating': 4.5,
        'calories': 280,
        'prepTimeMinutes': 12,
        'imagePath': _imageUrl('sup'),
        'isOffer': 0,
      },
      {
        'name': 'Sup Komplet',
        'description':
            'Sup komplet dengan ayam, bakso, sayuran, telur, dan nasi.',
        'price': 38000.0,
        'category': 'Sup',
        'stock': 15,
        'rating': 4.7,
        'calories': 540,
        'prepTimeMinutes': 16,
        'imagePath': _imageUrl('sup_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Kentang Goreng',
        'description': 'Kentang goreng renyah dengan saus tomat.',
        'price': 18000.0,
        'category': 'Snack',
        'stock': 35,
        'rating': 4.4,
        'calories': 320,
        'prepTimeMinutes': 8,
        'imagePath': _imageUrl('snack'),
        'isOffer': 0,
      },
      {
        'name': 'Paket Snack Komplet',
        'description':
            'Paket camilan berisi kentang, nugget, sosis, dan saus pilihan.',
        'price': 38000.0,
        'category': 'Snack',
        'stock': 22,
        'rating': 4.7,
        'calories': 620,
        'prepTimeMinutes': 12,
        'imagePath': _imageUrl('snack_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Puding Cokelat',
        'description': 'Puding cokelat lembut dengan saus cokelat manis.',
        'price': 15000.0,
        'category': 'Dessert',
        'stock': 30,
        'rating': 4.5,
        'calories': 240,
        'prepTimeMinutes': 5,
        'imagePath': _imageUrl('dessert'),
        'isOffer': 0,
      },
      {
        'name': 'Dessert Komplet',
        'description':
            'Paket dessert lengkap berisi kue, puding, buah, dan es krim.',
        'price': 42000.0,
        'category': 'Dessert',
        'stock': 18,
        'rating': 4.8,
        'calories': 580,
        'prepTimeMinutes': 8,
        'imagePath': _imageUrl('dessert_complete'),
        'isOffer': 1,
      },
      {
        'name': 'Kopi Hitam',
        'description': 'Kopi hitam harum dengan rasa kuat dan nikmat.',
        'price': 15000.0,
        'category': 'Kopi & Teh',
        'stock': 60,
        'rating': 4.5,
        'calories': 20,
        'prepTimeMinutes': 5,
        'imagePath': _imageUrl('coffee_tea'),
        'isOffer': 0,
      },
      {
        'name': 'Kopi Susu Komplet',
        'description':
            'Kopi susu creamy dengan pilihan roti dan camilan kecil.',
        'price': 30000.0,
        'category': 'Kopi & Teh',
        'stock': 40,
        'rating': 4.7,
        'calories': 260,
        'prepTimeMinutes': 7,
        'imagePath': _imageUrl('coffee_tea_complete'),
        'isOffer': 1,
      },
    ];

    for (final p in sampleProducts) {
      final existing = await db.query(
        'products',
        columns: ['id'],
        where: 'name = ?',
        whereArgs: [p['name']],
        limit: 1,
      );
      if (existing.isEmpty) {
        await db.insert('products', p);
      }
    }
  }
}
