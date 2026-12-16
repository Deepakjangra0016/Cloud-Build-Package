import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

String randomId() => List.generate(16, (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2,'0')).join();
class LocalRecord {
  final String id,project,status,updated;
  final Map<String,String> values;
  LocalRecord(this.id,this.project,this.status,this.updated,this.values);
  factory LocalRecord.fromRow(Map<String,Object?> row)=>LocalRecord(row['id'] as String,row['project'] as String,row['status'] as String,row['updated'] as String,Map<String,String>.from(jsonDecode(row['values_json'] as String) as Map));
}
class DemoStore {
  late Database db;
  Future<void> open() async {
    const secure=FlutterSecureStorage();
    const keyName='synthetic_demo_db_key_v1';
    final file=p.join(await getDatabasesPath(),'redcap_synthetic_v1.db');
    var key=await secure.read(key:keyName);
    if(key==null) {
      if(await databaseExists(file)) throw StateError('Existing vault key unavailable; refusing replacement.');
      key=randomId()+randomId(); await secure.write(key:keyName,value:key);
    }
    db=await openDatabase(file,password:key,version:1,onConfigure:(d) async { await d.execute('PRAGMA foreign_keys=ON'); },onCreate:(d,v) async {
      await d.execute('CREATE TABLE records(id TEXT PRIMARY KEY, project TEXT NOT NULL, status TEXT NOT NULL, updated TEXT NOT NULL, values_json TEXT NOT NULL)');
      await d.execute('CREATE TABLE outbox(op_id TEXT PRIMARY KEY, record_id TEXT UNIQUE NOT NULL REFERENCES records(id), payload TEXT NOT NULL, created TEXT NOT NULL)');
      await d.execute('CREATE TABLE audit(id INTEGER PRIMARY KEY AUTOINCREMENT, record_id TEXT, action TEXT NOT NULL, at TEXT NOT NULL)');
      await d.execute('CREATE TABLE settings(key TEXT PRIMARY KEY,value TEXT NOT NULL)');
    });
    final cipher=await db.rawQuery('PRAGMA cipher_version');
    if(cipher.isEmpty||cipher.first.values.first.toString().isEmpty) {await db.close();throw StateError('SQLCipher not available');}
  }
  Future<List<LocalRecord>> records() async => (await db.query('records',orderBy:'updated DESC')).map(LocalRecord.fromRow).toList();
  Future<bool> autoDemo() async => (await db.query('settings',where:'key=?',whereArgs:['demo_auto'])).any((r)=>r['value']=='1');
  Future<void> setAutoDemo(bool value) async {await db.insert('settings',{'key':'demo_auto','value':value?'1':'0'},conflictAlgorithm:ConflictAlgorithm.replace);}
  Future<void> save(String id,String project,Map<String,String> values,bool complete) async {
    final at=DateTime.now().toUtc().toIso8601String(), payload=jsonEncode(values);
    await db.transaction((t) async {
      await t.rawInsert('INSERT INTO records(id,project,status,updated,values_json) VALUES(?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET status=excluded.status,updated=excluded.updated,values_json=excluded.values_json',[id,project,complete?'queued':'draft',at,payload]);
      await t.delete('outbox',where:'record_id=?',whereArgs:[id]);
      if(complete) await t.insert('outbox',{'op_id':randomId(),'record_id':id,'payload':payload,'created':at});
      await t.insert('audit',{'record_id':id,'action':complete?'queue':'save_draft','at':at});
    });
  }
  Future<int> simulateSync() async => db.transaction((t) async {
    final rows=await t.query('outbox');
    for(final r in rows) {
      final id=r['record_id'];
      await t.update('records',{'status':'simulated'},where:'id=?',whereArgs:[id]);
      await t.insert('audit',{'record_id':id,'action':'demo_ack_no_network','at':DateTime.now().toUtc().toIso8601String()});
      await t.delete('outbox',where:'op_id=?',whereArgs:[r['op_id']]);
    } return rows.length;
  });
}
