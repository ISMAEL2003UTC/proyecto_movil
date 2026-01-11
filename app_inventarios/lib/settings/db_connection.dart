import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseConnection {
  static final DatabaseConnection instance = DatabaseConnection.internal();
  factory DatabaseConnection() => instance;
  DatabaseConnection.internal();

  static Database? database;

  // Obtener conexión
  Future<Database> get db async {
    if (database != null) return database!;
    database = await inicializarDb();
    return database!;
  }
  // Inicializar BD
  Future<Database> inicializarDb() async {
    final rutaDb = await getDatabasesPath();
    final rutaFinal = join(rutaDb, 'inventario.db');

    return await openDatabase(
      rutaFinal,
      version: 1,
      onConfigure: (db) async {
        // Activar claves foráneas en SQLite
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (Database db, int version) async {
        // ----- CATEGORIAS 
        await db.execute('''
          CREATE TABLE categorias (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            descripcion TEXT
          )
        ''');

        // ----- PRODUCTOS 
        await db.execute('''
          CREATE TABLE productos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            codigo_barras TEXT UNIQUE NOT NULL,
            nombre TEXT NOT NULL,
            descripcion TEXT,
            precio REAL NOT NULL,
            stock INTEGER NOT NULL,
            id_categoria INTEGER,
            id_proveedor INTEGER,
            FOREIGN KEY (id_categoria) REFERENCES categorias(id)
            FOREIGN KEY (id_proveedor) REFERENCES proveedores(id)
          )
        ''');

        //----USUARIOS 
        //await db.execute('''
          //CREATE TABLE usuarios (
            //id INTEGER PRIMARY KEY AUTOINCREMENT,
            //nombre TEXT NOT NULL,
            //usuario TEXT UNIQUE NOT NULL,
            //password TEXT NOT NULL,
            //rol TEXT NOT NULL
          //)
        //''');

        // ----- VENTAS 
        await db.execute('''
          CREATE TABLE ventas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fecha TEXT NOT NULL,
            total REAL NOT NULL,
            metodo_pago TEXT,
            id_usuario INTEGER,
            FOREIGN KEY (id_usuario) REFERENCES usuarios(id) //-- ver si se va a usar mismo login
          )
        ''');

        // ----- DETALLE VENTAS 
        await db.execute('''
          CREATE TABLE detalle_ventas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_venta INTEGER NOT NULL,
            id_producto INTEGER NOT NULL,
            cantidad INTEGER NOT NULL,
            precio_unitario REAL NOT NULL,
            subtotal REAL NOT NULL,
            FOREIGN KEY (id_venta) REFERENCES ventas(id),
            FOREIGN KEY (id_producto) REFERENCES productos(id)
          )
        ''');

        // ----- MOVIMIENTOS 
        await db.execute('''
          CREATE TABLE movimientos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            id_producto INTEGER NOT NULL,
            tipo TEXT CHECK(tipo IN ('ENTRADA','SALIDA')) NOT NULL,
            cantidad INTEGER NOT NULL,
            fecha TEXT NOT NULL,
            observacion TEXT,
            FOREIGN KEY (id_producto) REFERENCES productos(id)
          )
        ''');
        // ------ PROVEEDORES
        await db.execute('''
          CREATE TABLE proveedores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            telefono TEXT,
            email TEXT
          ) 
        ''');
      },
    );
  }
}
