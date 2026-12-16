import '../models/braking_event.dart';
import 'database_service.dart';

class BrakingService extends DatabaseService<BrakingEvent> {
  BrakingService() : super('frenazos', BrakingEvent.fromJson);
  Future<bool> register(BrakingEvent event) => insert(event.toJson());
  Future<List<BrakingEvent>?> getEvents() => history();
  Future<List<BrakingEvent>?> recentAlerts() => query((client) async {
    final rows = await client
        .from(table)
        .select()
        .eq('es_peligroso', true)
        .order('fecha', ascending: false)
        .order('id', ascending: false)
        .limit(5);
    return rows.map(decode).toList();
  });
  Stream<BrakingEvent> watchAlerts({void Function(bool)? onConnection}) =>
      inserts(onConnection: onConnection).where((event) => event.esPeligroso);
}
