import '../models/braking_event.dart';
import 'database_service.dart';

class BrakingService extends DatabaseService<BrakingEvent> {
  BrakingService() : super('frenazos', BrakingEvent.fromJson);
  Future<bool> register(BrakingEvent event) => insert(event.toJson());
  Future<List<BrakingEvent>?> getEvents() => history();
  Stream<BrakingEvent> watchAlerts() =>
      inserts().where((event) => event.esPeligroso);
}
