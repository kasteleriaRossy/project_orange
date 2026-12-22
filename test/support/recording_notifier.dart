import 'package:project_orange/services/app_notifier.dart';

/// Um aviso que o app pediu para mostrar.
class ShownNotice {
  const ShownNotice(this.id, this.title, this.body);

  final int id;
  final String title;
  final String body;
}

/// Notificador de teste: guarda o que foi pedido em vez de mostrar.
class RecordingNotifier implements AppNotifier {
  final List<ShownNotice> shown = [];

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    shown.add(ShownNotice(id, title, body));
  }
}
