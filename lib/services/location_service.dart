import '../models/location_record.dart';
import 'database_service.dart';

class LocationService extends DatabaseService<LocationRecord> {
  LocationService() : super('ubicaciones', LocationRecord.fromJson);
  Future<bool> save(LocationRecord location) => insert(location.toJson());
  Future<LocationRecord?> latest() => query<LocationRecord?>((client) async {
    final row = await client
        .from(table)
        .select()
        .order('fecha', ascending: false)
        .order('id', ascending: false)
        .limit(1)
        .maybeSingle();
    return row == null ? null : decode(row);
  });
  Stream<LocationRecord> watchLocations({void Function(bool)? onConnection}) =>
      inserts(onConnection: onConnection);
}
