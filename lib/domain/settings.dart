import 'validation.dart';

/// Configurações do app. Os valores padrão seguem as regras RN02 a RN07.
class Settings {
  Settings({
    this.defaultFocusMin = 25,
    this.defaultBreakMin = 5,
    this.minFocusMin = 15,
    this.longBreakMin = 15,
    this.maxFocusMin = 60,
    this.extensionMin = 5,
    this.maxExtensions = 2,
    this.warningLeadMin = 2,
    this.lessonWarningLeadMin = 15,
  }) {
    ensure(maxFocusMin >= 1, 'maxFocusMin deve ser pelo menos 1');
    ensure(
      defaultFocusMin >= 1 && defaultFocusMin <= maxFocusMin,
      'o foco padrão deve estar entre 1 e maxFocusMin',
    );
    ensure(
      minFocusMin >= 1 && minFocusMin <= defaultFocusMin,
      'o foco mínimo deve ficar entre 1 e o foco padrão',
    );
    ensure(defaultBreakMin >= 1, 'a pausa padrão deve ser de pelo menos 1 min');
    ensure(
      longBreakMin >= 15 && longBreakMin <= 30,
      'a pausa longa deve ficar entre 15 e 30 min',
    );
    ensure(extensionMin >= 1, 'a extensão deve ser de pelo menos 1 min');
    ensure(maxExtensions >= 0, 'maxExtensions não pode ser negativo');
    ensure(warningLeadMin >= 0, 'o aviso prévio não pode ser negativo');
    ensure(
      lessonWarningLeadMin >= 0,
      'o aviso prévio da aula não pode ser negativo',
    );
  }

  final int defaultFocusMin;
  final int defaultBreakMin;

  /// Menor foco que o planejador cria (RN04).
  final int minFocusMin;
  final int longBreakMin;
  final int maxFocusMin;
  final int extensionMin;
  final int maxExtensions;
  final int warningLeadMin;

  /// Minutos antes do fim do bloco em que a aula recebe um aviso (RN03).
  final int lessonWarningLeadMin;
}