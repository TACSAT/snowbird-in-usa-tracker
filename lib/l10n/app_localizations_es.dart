// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appDisclaimerTitle =>
      'Una herramienta de seguimiento personal, no una asesoría';

  @override
  String appDisclaimerBody(String appName) {
    return '$appName cuenta los días que pasa en cada lugar que registra y le permite imprimir o compartir ese registro. No da asesoría migratoria, fiscal ni legal, y no le dice si una estancia es “segura”. Consulte su situación con un profesional calificado.';
  }

  @override
  String get appDisclaimerAcknowledge => 'Entiendo';

  @override
  String get backupReminderTitle => 'Cómo mantener seguros sus datos';

  @override
  String backupReminderBody(String appName) {
    return '$appName guarda todo solo en este dispositivo: nunca se nos envía nada. Sus estancias se incluyen en la copia de seguridad normal de su teléfono (iCloud o Google), así que pasan automáticamente a un teléfono nuevo. Asegúrese de que la copia de seguridad de su teléfono esté activada.';
  }

  @override
  String get backupReminderAcknowledge => 'Entendido';

  @override
  String get tripStatusActual => 'Real';

  @override
  String get tripStatusPlanned => 'Planeada';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get tripListEmpty =>
      'Todavía no hay estancias registradas.\nToque + para agregar la primera.';

  @override
  String get addTrip => 'Agregar estancia';

  @override
  String get editTrip => 'Editar estancia';

  @override
  String get deleteTrip => 'Eliminar estancia';

  @override
  String get deleteTripConfirm =>
      '¿Eliminar esta estancia? Esta acción no se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get fieldArrivalDate => 'Fecha de llegada';

  @override
  String get fieldDepartureDate => 'Fecha de salida';

  @override
  String get fieldNotes => 'Notas (opcional)';

  @override
  String get errorDepartureBefore =>
      'La salida debe ser el mismo día de la llegada o después.';

  @override
  String aboutTitle(String appName) {
    return 'Acerca de $appName';
  }

  @override
  String aboutAuthor(String maker) {
    return 'Creada y mantenida por $maker';
  }

  @override
  String get windowLast365 => 'Últimos 365 días';

  @override
  String get windowThisYear => 'Este año calendario';

  @override
  String get windowLastYear => 'Año calendario anterior';

  @override
  String get windowCustom => 'Período personalizado';

  @override
  String get alertsTitle => 'Mis alertas';

  @override
  String get alertsTooltip => 'Mis alertas';

  @override
  String alertsEmpty(String appName) {
    return 'No hay alertas.\n$appName no fija ningún límite propio. Si quiere un recordatorio al llegar a un número que usted elija, toque + para crear uno.';
  }

  @override
  String get addAlert => 'Agregar alerta';

  @override
  String get editAlert => 'Editar alerta';

  @override
  String get deleteAlert => 'Eliminar alerta';

  @override
  String get deleteAlertConfirm =>
      '¿Eliminar esta alerta? Sus estancias no cambian.';

  @override
  String get alertLabelField => 'Nombre (opcional)';

  @override
  String get alertThresholdField => 'Avisarme al llegar a este número de días';

  @override
  String get alertWindowField => 'Contados en los últimos (días)';

  @override
  String get alertWindowHelper => 'Por ejemplo, 36 meses son unos 1095 días.';

  @override
  String get alertTimeField => 'Hora del aviso';

  @override
  String get alertLeadField => 'Anticipación';

  @override
  String get alertLeadDaysField => 'Días antes';

  @override
  String get alertLeadHoursField => 'Horas antes';

  @override
  String get alertEnabledToggle => 'Activa';

  @override
  String alertSummary(int threshold, int window) {
    return '$threshold días en los últimos $window días';
  }

  @override
  String alertProjectedReach(String date) {
    return 'Fecha prevista para llegar a su meta: $date';
  }

  @override
  String get alertNotReached =>
      'No se alcanza con sus estancias actuales y planeadas';

  @override
  String alertRangeError(int min, int max) {
    return 'Escriba un número entero entre $min y $max.';
  }

  @override
  String alertPermissionDenied(String appName) {
    return 'Las notificaciones de $appName están desactivadas en la configuración de su dispositivo, así que esta alerta no se puede entregar.';
  }

  @override
  String get alertNotificationTitle => 'Su meta de días';

  @override
  String alertNotificationBodyToday(int threshold, int window) {
    return 'Hoy llega a $threshold días en su período de $window días: la meta que usted fijó.';
  }

  @override
  String alertNotificationBodyAdvance(String date, int threshold, int window) {
    return 'El $date llegará a $threshold días en su período de $window días: la meta que usted fijó.';
  }

  @override
  String get alertChannelName => 'Sus metas de días';

  @override
  String get alertChannelDescription =>
      'Recordatorios que usted creó para las metas de días que usted mismo fijó.';

  @override
  String get summaryHeading => 'Días de presencia';

  @override
  String get tripTypeLabel => 'Tipo de estancia';

  @override
  String get fieldTripName => 'Nombre de la estancia (opcional)';

  @override
  String get fieldTripNameHelper =>
      'Un nombre que le ayude a recordar el motivo de esta estancia.';

  @override
  String get fieldJourney => 'Viaje (opcional)';

  @override
  String get fieldJourneyHelper =>
      'Las estancias con el mismo nombre de viaje se agrupan, por ejemplo, Invierno 2027. Se sugieren los nombres que ya usó.';

  @override
  String get listByDate => 'Por fecha';

  @override
  String get listByJourney => 'Por viaje';

  @override
  String get journeyNone => 'Sin viaje';

  @override
  String journeySummary(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estancias',
      one: '1 estancia',
    );
    return '$_temp0, $from – $to';
  }

  @override
  String get journeyRename => 'Cambiar el nombre del viaje';

  @override
  String get journeyRenameField => 'Nombre del viaje';

  @override
  String get journeyRenameHelper =>
      'Cambia todas las estancias de este viaje. Déjelo vacío para sacarlas del viaje; si el nombre ya existe, los dos viajes se unen.';

  @override
  String get entryDetailsTitle => 'Cruce de entrada (opcional)';

  @override
  String get exitDetailsTitle => 'Cruce de salida (opcional)';

  @override
  String get fieldCrossingTime => 'Hora (opcional)';

  @override
  String get fieldTimeZone => 'Zona horaria (opcional)';

  @override
  String get fieldLocation => 'Lugar del cruce (opcional)';

  @override
  String get fieldMeansOfTravel => 'Medio de transporte (opcional)';

  @override
  String get fieldCarrier => 'Compañía de transporte (opcional)';

  @override
  String get optionalNotSet => 'Sin indicar';

  @override
  String get errorArrivalRequired => 'Elija una fecha de llegada.';

  @override
  String get errorDepartureRequired => 'Elija una fecha de salida.';

  @override
  String tripSubtitle(String arrival, String departure, String days) {
    return '$arrival – $departure · $days';
  }

  @override
  String get exportRecord => 'Exportar registro';

  @override
  String get exportAsPdf => 'Documento PDF';

  @override
  String get exportAsImage => 'Imagen (PNG)';

  @override
  String get exportAsCsv => 'Hoja de cálculo (CSV)';

  @override
  String get exportPrint => 'Imprimir';

  @override
  String exportError(String reason) {
    return 'No se pudo crear la exportación: $reason';
  }

  @override
  String get exportEmpty =>
      'Primero agregue una estancia: todavía no hay nada que exportar.';

  @override
  String get recordHeading => 'Registro de presencia en Estados Unidos';

  @override
  String recordAsOf(String date) {
    return 'Al $date';
  }

  @override
  String get recordDisclaimer =>
      'Este es un registro personal que lleva usted mismo. No es una asesoría, ni una prueba verificada, ni un documento oficial. No da ninguna opinión migratoria, fiscal ni legal. Consulte su situación con un profesional calificado.';

  @override
  String get recordSummaryTitle =>
      'Días de presencia en Estados Unidos (reales)';

  @override
  String get recordSptLabel => 'Cifra de presencia sustancial';

  @override
  String get recordSptFormula =>
      'año actual + ⅓ del año anterior + ⅙ del año previo a ese';

  @override
  String get recordColDates => 'Fechas';

  @override
  String get recordColDays => 'Días';

  @override
  String get recordColStatus => 'Tipo';

  @override
  String get recordColDetails => 'Estancia / detalles';

  @override
  String recordAuthor(String appName, String maker) {
    return 'Llevado con $appName · $maker';
  }

  @override
  String get menuSettings => 'Configuración';

  @override
  String get menuAbout => 'Acerca de';

  @override
  String get menuReference => 'Información por lugar';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTextSize => 'Tamaño del texto en esta app';

  @override
  String get optionFollowPhone => 'Igual que el teléfono';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get textSizeSample => 'Texto de ejemplo en este tamaño';

  @override
  String aboutVersion(String version, String build) {
    return 'Versión $version (compilación $build)';
  }

  @override
  String get languageSpanish => 'Español (borrador)';

  @override
  String get translationDraftNote =>
      'Borrador: una persona que domine el español todavía no ha revisado esta traducción.';

  @override
  String get aboutPrivacyTitle => 'Su privacidad';

  @override
  String aboutPrivacyBody(String appName) {
    return '$appName no usa cuentas, ni la nube, ni rastreo. Todo lo que usted escribe se queda en este dispositivo y nunca se envía al desarrollador. Sus datos se incluyen en la copia de seguridad normal de su teléfono (iCloud o Google), así que pasan con usted a un teléfono nuevo.';
  }

  @override
  String get aboutSourceButton => 'Ver el código fuente';

  @override
  String get linkError => 'No se pudo abrir el enlace.';

  @override
  String get referenceTitle => 'Información por lugar';

  @override
  String referenceIntro(String appName) {
    return 'Información neutral sobre cada lugar que cuenta la app. $appName no fija ningún límite: usted escribe los suyos en Mis alertas. Esta página no es una asesoría: consulte su situación con un profesional calificado.';
  }

  @override
  String get referenceSptTitle => 'Prueba de presencia sustancial de EE. UU.';

  @override
  String referenceSptBody(String appName) {
    return 'Una prueba de residencia fiscal de Estados Unidos que se basa en una cuenta ponderada de tres años: todos sus días de este año, más un tercio de los del año pasado, más un sexto de los del año anterior a ese. $appName muestra esta cifra como un número neutral.';
  }

  @override
  String get referenceHealthTitle => 'Cobertura de salud provincial';

  @override
  String get referenceHealthBody =>
      'Muchos planes de salud provinciales de Canadá piden que usted esté físicamente en su provincia un número mínimo de días al año. El número exacto varía según la provincia y cambia con el tiempo: consulte la regla vigente de su plan.';

  @override
  String get referenceEntryTitle => 'Duración de una visita a EE. UU.';

  @override
  String get referenceEntryBody =>
      'Por lo general, a un visitante se le admite por un tiempo limitado en cada entrada, a criterio del agente fronterizo. La fecha límite de su admisión aparece en su registro I-94. Los cruces por tierra no siempre quedan registrados, y por eso es importante que lleve sus propias fechas.';

  @override
  String get referenceMythTitle => 'No hay un límite acumulado único';

  @override
  String referenceMythBody(String appName) {
    return 'No existe un límite único de “días” acumulados que esta app pueda aplicar por usted. Los abogados de inmigración suelen decir que la “regla de los 180 días” es un mito; lo que de verdad cuenta es la admisión en cada entrada, el criterio del agente y otras pruebas fiscales aparte. Por eso $appName cuenta y nunca juzga.';
  }

  @override
  String get sptDisclaimer =>
      'Una cifra neutral, no una asesoría. Toque para ver el contexto.';

  @override
  String get alertKindLabel => 'Qué vigilar';

  @override
  String get alertKindDayCount => 'Días en un período';

  @override
  String get alertKindSinceVisit => 'Tiempo desde la última estancia';

  @override
  String get alertThresholdSinceField =>
      'Avisarme cuando pasen estos días desde mi última estancia';

  @override
  String get alertSinceHelper => 'Por ejemplo, 1825 días son unos 5 años.';

  @override
  String alertSummarySince(int threshold) {
    return '$threshold días desde la última estancia';
  }

  @override
  String get alertNoVisits =>
      'Primero agregue una estancia real: todavía no hay ninguna desde la cual contar';

  @override
  String alertNotificationBodySince(String date, int threshold) {
    return 'Al $date, han pasado $threshold días desde su última estancia: la meta que usted fijó.';
  }

  @override
  String get tripStillInUs => 'Sigo aquí';

  @override
  String get tripStillInUsHelper =>
      'Déjelo activado hasta que sepa su fecha de salida. Los días se cuentan hasta hoy.';

  @override
  String get tripOngoing => 'en curso';

  @override
  String tripDaysSoFar(String days) {
    return '$days hasta ahora';
  }

  @override
  String get tripStatusCurrent => 'En curso';

  @override
  String get errorTripOverlap =>
      'Estas fechas se cruzan con otra estancia real. Salir y volver el mismo día no es problema.';

  @override
  String get errorFutureArrival =>
      'Una estancia real no puede empezar en el futuro. Elija Planeada.';

  @override
  String get errorSaveFailed =>
      'No se pudo guardar el cambio en este dispositivo.';

  @override
  String get storageProblemTitle =>
      'No se pudieron leer algunos datos guardados';

  @override
  String get storageProblemBody =>
      'No se pudo leer una parte de sus datos guardados, así que no se muestra ni se cuenta. No se borró nada: el original se conserva en este dispositivo, aunque usted haga cambios.';

  @override
  String storageNewerBody(String appName) {
    return 'Sus datos se guardaron con una versión más nueva de $appName. Actualice la app. Mientras tanto, los cambios a esos datos no se pueden guardar, para no sobrescribir nada.';
  }

  @override
  String get alertInUsNow =>
      'Se medirá cuando registre la salida de su estancia en curso';

  @override
  String recordEntryLabel(String details) {
    return 'Entrada: $details';
  }

  @override
  String recordExitLabel(String details) {
    return 'Salida: $details';
  }

  @override
  String get clearTime => 'Borrar la hora';

  @override
  String get errorTimeRequired => 'Elija la hora del aviso.';

  @override
  String get alertReached => 'Alcanzada al día de hoy';

  @override
  String get exploreTitle => 'Explorar días y planes';

  @override
  String get exploreRangeHeading => 'Días en un período';

  @override
  String get rangeFrom => 'Desde';

  @override
  String get rangeTo => 'Hasta';

  @override
  String rangeActual(String days) {
    return 'Días reales hasta ahora: $days';
  }

  @override
  String rangeWithPlanned(String days) {
    return 'Con las estancias planeadas: $days';
  }

  @override
  String get whatIfHeading => '¿Y si hago esta estancia?';

  @override
  String get whatIfIntro =>
      'Elija fechas posibles para ver sus cuentas. No se guarda nada a menos que usted lo decida.';

  @override
  String get whatIfArrival => 'Llegada posible';

  @override
  String get whatIfDeparture => 'Salida posible';

  @override
  String whatIfWithout(String value) {
    return 'Sin esta estancia: $value';
  }

  @override
  String whatIfWith(String value) {
    return 'Con esta estancia: $value';
  }

  @override
  String whatIfYear(String year, String date) {
    return 'Año calendario $year, hasta el $date';
  }

  @override
  String whatIfLast365(String date) {
    return '365 días que terminan el $date';
  }

  @override
  String whatIfSpt(String date) {
    return 'Cifra de presencia sustancial, prevista al $date';
  }

  @override
  String get whatIfSave => 'Guardar como estancia planeada';

  @override
  String get whatIfSaved => 'Estancia planeada guardada.';

  @override
  String get whatIfClear => 'Borrar';

  @override
  String get assumeOpenTrip =>
      'Las cuentas que incluyen estancias planeadas suponen que su estancia en curso continúa hasta que registre una salida.';

  @override
  String assumeStalePlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Incluye $count estancias planeadas cuyas fechas ya pasaron. Márquelas como reales o elimínelas.',
      one:
          'Incluye 1 estancia planeada cuyas fechas ya pasaron. Márquela como real o elimínela.',
    );
    return '$_temp0';
  }

  @override
  String errorTooManyTrips(int count) {
    return 'Llegó al límite de $count estancias. Elimine una para agregar otra.';
  }

  @override
  String alertToggleLabel(String name) {
    return 'Alerta activa: $name';
  }

  @override
  String get exportAsText => 'Texto simple (para lectores de pantalla)';

  @override
  String recordLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String recordTripNumber(int number, int total) {
    return 'Estancia $number de $total';
  }

  @override
  String get recordTripName => 'Nombre de la estancia';

  @override
  String get recordNotes => 'Notas';

  @override
  String get settingsHighContrast => 'Alto contraste y texto en negrita';

  @override
  String get settingsHighContrastHelper =>
      'Si está desactivado, se usan los ajustes de contraste y texto en negrita de su teléfono, cuando existan.';

  @override
  String get aboutHelpTitle => 'Ayuda y planes';

  @override
  String get aboutReport => 'Informar de un problema';

  @override
  String get aboutRequest => 'Pedir una función';

  @override
  String get aboutStatus => 'Ver el estado de informes y pedidos';

  @override
  String get aboutRoadmap => 'Lo que está previsto';

  @override
  String get aboutContribute => 'Hacer una contribución voluntaria';

  @override
  String aboutContributeNote(String maker) {
    return 'Las contribuciones son opcionales y no desbloquean nada: todas las funciones son gratuitas. Estos botones abren $maker, o GitHub para el código fuente, en su navegador.';
  }

  @override
  String get aboutPrivacyPolicy => 'Política de privacidad';

  @override
  String placeName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'CA': 'Canadá',
        'US': 'Estados Unidos',
        'MX': 'México',
        'PM': 'San Pedro y Miquelón',
        'PR': 'Puerto Rico',
        'VI': 'Islas Vírgenes de los Estados Unidos',
        'GU': 'Guam',
        'AS': 'Samoa Americana',
        'MP': 'Islas Marianas del Norte',
        'ZZ': 'Otro lugar',
        'CA_AB': 'Alberta',
        'CA_BC': 'Columbia Británica',
        'CA_MB': 'Manitoba',
        'CA_NB': 'Nuevo Brunswick',
        'CA_NL': 'Terranova y Labrador',
        'CA_NS': 'Nueva Escocia',
        'CA_NT': 'Territorios del Noroeste',
        'CA_NU': 'Nunavut',
        'CA_ON': 'Ontario',
        'CA_PE': 'Isla del Príncipe Eduardo',
        'CA_QC': 'Quebec',
        'CA_SK': 'Saskatchewan',
        'CA_YT': 'Yukón',
        'US_AL': 'Alabama',
        'US_AK': 'Alaska',
        'US_AZ': 'Arizona',
        'US_AR': 'Arkansas',
        'US_CA': 'California',
        'US_CO': 'Colorado',
        'US_CT': 'Connecticut',
        'US_DE': 'Delaware',
        'US_DC': 'Distrito de Columbia',
        'US_FL': 'Florida',
        'US_GA': 'Georgia',
        'US_HI': 'Hawái',
        'US_ID': 'Idaho',
        'US_IL': 'Illinois',
        'US_IN': 'Indiana',
        'US_IA': 'Iowa',
        'US_KS': 'Kansas',
        'US_KY': 'Kentucky',
        'US_LA': 'Luisiana',
        'US_ME': 'Maine',
        'US_MD': 'Maryland',
        'US_MA': 'Massachusetts',
        'US_MI': 'Míchigan',
        'US_MN': 'Minnesota',
        'US_MS': 'Misisipi',
        'US_MO': 'Misuri',
        'US_MT': 'Montana',
        'US_NE': 'Nebraska',
        'US_NV': 'Nevada',
        'US_NH': 'Nuevo Hampshire',
        'US_NJ': 'Nueva Jersey',
        'US_NM': 'Nuevo México',
        'US_NY': 'Nueva York',
        'US_NC': 'Carolina del Norte',
        'US_ND': 'Dakota del Norte',
        'US_OH': 'Ohio',
        'US_OK': 'Oklahoma',
        'US_OR': 'Oregón',
        'US_PA': 'Pensilvania',
        'US_RI': 'Rhode Island',
        'US_SC': 'Carolina del Sur',
        'US_SD': 'Dakota del Sur',
        'US_TN': 'Tennessee',
        'US_TX': 'Texas',
        'US_UT': 'Utah',
        'US_VT': 'Vermont',
        'US_VA': 'Virginia',
        'US_WA': 'Washington',
        'US_WV': 'Virginia Occidental',
        'US_WI': 'Wisconsin',
        'US_WY': 'Wyoming',
        'MX_AGU': 'Aguascalientes',
        'MX_BCN': 'Baja California',
        'MX_BCS': 'Baja California Sur',
        'MX_CAM': 'Campeche',
        'MX_CHH': 'Chihuahua',
        'MX_CHP': 'Chiapas',
        'MX_CMX': 'Ciudad de México',
        'MX_COA': 'Coahuila',
        'MX_COL': 'Colima',
        'MX_DUR': 'Durango',
        'MX_GRO': 'Guerrero',
        'MX_GUA': 'Guanajuato',
        'MX_HID': 'Hidalgo',
        'MX_JAL': 'Jalisco',
        'MX_MEX': 'Estado de México',
        'MX_MIC': 'Michoacán',
        'MX_MOR': 'Morelos',
        'MX_NAY': 'Nayarit',
        'MX_NLE': 'Nuevo León',
        'MX_OAX': 'Oaxaca',
        'MX_PUE': 'Puebla',
        'MX_QUE': 'Querétaro',
        'MX_ROO': 'Quintana Roo',
        'MX_SIN': 'Sinaloa',
        'MX_SLP': 'San Luis Potosí',
        'MX_SON': 'Sonora',
        'MX_TAB': 'Tabasco',
        'MX_TAM': 'Tamaulipas',
        'MX_TLA': 'Tlaxcala',
        'MX_VER': 'Veracruz',
        'MX_YUC': 'Yucatán',
        'MX_ZAC': 'Zacatecas',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String placeInCountry(String region, String country) {
    return '$region, $country';
  }

  @override
  String placeElsewhereNamed(String name) {
    return 'Otro lugar ($name)';
  }

  @override
  String placeWholeCountry(String country) {
    return '$country, región sin registrar';
  }

  @override
  String get fieldPlace => 'Lugar';

  @override
  String get errorPlaceRequired => 'Elija un lugar.';

  @override
  String get fieldElsewhereName => 'Nombre del país (opcional)';

  @override
  String get placePickerTitle => 'Elegir un lugar';

  @override
  String get placeSearchHint => 'Buscar por nombre';

  @override
  String get placeRecent => 'Recientes';

  @override
  String get placeCountries => 'Países';

  @override
  String get placeNoMatch => 'Ningún lugar coincide con ese nombre.';

  @override
  String get placeChooseRegion => 'Provincia, territorio o estado';

  @override
  String tripPlaceSubtitle(String place, String rest) {
    return '$place · $rest';
  }

  @override
  String get addNextStop => 'Agregar la siguiente parada';

  @override
  String get movedOn => 'Cambié de lugar…';

  @override
  String moveConfirmTitle(String place) {
    return 'Lugar nuevo: $place';
  }

  @override
  String get moveDateLabel => 'Fecha del cambio';

  @override
  String moveExplain(String from, String to) {
    return 'La estancia actual ($from) termina en esta fecha y una nueva ($to) empieza el mismo día. Ese día cuenta en los dos lugares.';
  }

  @override
  String get errorMoveBeforeArrival =>
      'El cambio no puede ser anterior al inicio de la estancia actual.';

  @override
  String get splitStay => 'Dividir en dos lugares';

  @override
  String get splitTitle => 'Dividir esta estancia';

  @override
  String get splitDateLabel => 'Segundo lugar a partir del';

  @override
  String get splitBeforeLabel => 'Lugar antes de esa fecha';

  @override
  String get splitAfterLabel => 'Lugar a partir de esa fecha';

  @override
  String splitExplain(String country) {
    return 'Las dos partes siguen en el mismo país ($country), así que su total no cambia. La fecha que elija termina la primera parte y empieza la segunda, así que cuenta en los dos lugares.';
  }

  @override
  String get errorSplitDate => 'Elija una fecha dentro de la estancia.';

  @override
  String get visitsTitle => 'Visitas de un día';

  @override
  String get visitsExplain =>
      'Una visita de un día es una parte del día en otro lugar, sin mudarse allí: trabajo, compras o una cita. Cuenta como un día de presencia en ese lugar, sin registrar una estancia de ida y otra de vuelta.';

  @override
  String get visitsEmpty => 'No hay visitas de un día registradas.';

  @override
  String get addVisit => 'Agregar visita de un día';

  @override
  String get deleteVisit => 'Eliminar visita de un día';

  @override
  String get fieldVisitDate => 'Fecha de la visita';

  @override
  String errorTooManyVisits(int max) {
    return 'Llegó al límite de $max visitas de un día.';
  }

  @override
  String get tableColumnYear => 'Este año';

  @override
  String get tableColumnLast365 => 'Últimos 365';

  @override
  String tableRowSemantics(String place, String year, String last) {
    return '$place: $year este año calendario, $last en los últimos 365 días';
  }

  @override
  String get tableRegionNotRecorded => 'Región sin registrar';

  @override
  String get tableAssumed => 'Supuestos en casa';

  @override
  String get tableNotRecorded => 'Sin registrar';

  @override
  String get tableCrossingNote =>
      'Los días de cruce cuentan en los dos lugares, así que la suma de los lugares puede ser mayor que el calendario.';

  @override
  String tableNow(String place, String days) {
    return 'Ahora: $place, $days';
  }

  @override
  String get tableAnyPartNote => 'Se cuenta cualquier parte del día.';

  @override
  String get tableEndOfDayNote =>
      'Las filas marcadas “fin del día” cuentan el lugar donde estaba a la medianoche.';

  @override
  String get tableEndOfDayTag => 'fin del día';

  @override
  String get tableEmpty => 'No hay días registrados en estos períodos.';

  @override
  String get tableChoosePlaces => 'Elegir lugares';

  @override
  String get tableShowRegions => 'Mostrar regiones';

  @override
  String get tableHideRegions => 'Ocultar regiones';

  @override
  String get placesSettingsTitle => 'Lugares y casa';

  @override
  String get placesTrackedHeading => 'Lugares en la tabla';

  @override
  String get placesAutomatic => 'Mostrar los lugares con días registrados';

  @override
  String get placesAutomaticHelper =>
      'Desactívelo para elegir los lugares, su orden y cómo se cuentan los días.';

  @override
  String get placesAdd => 'Agregar lugar';

  @override
  String get placesRemove => 'Quitar';

  @override
  String get placesMoveUp => 'Subir';

  @override
  String get placesMoveDown => 'Bajar';

  @override
  String get placesPinned => 'Mostrar aunque no tenga días';

  @override
  String get placesConventionLabel => 'Cómo se cuentan los días';

  @override
  String get conventionAnyPart => 'Cualquier parte del día';

  @override
  String get conventionEndOfDay => 'Fin del día';

  @override
  String get conventionExplain =>
      'Cualquier parte del día: una fecha cuenta si usted estuvo allí en algún momento, así que un día de cruce cuenta en los dos lugares. Fin del día: una fecha cuenta en el lugar donde estaba a la medianoche. Las reglas cambian de un lugar a otro; la app no elige por usted.';

  @override
  String get homeHeading => 'Casa';

  @override
  String get homeSwitch => 'Contar en casa los días sin registrar';

  @override
  String get homeExplain =>
      'Si está activado, un día pasado sin estancia cuenta como un día supuesto en casa, y se muestra aparte de los días registrados. Los días en que sale y regresa también cuentan allí. Esto no es una declaración de residencia legal.';

  @override
  String get homeAddPeriod => 'Agregar lugar de casa';

  @override
  String homePeriod(String place, String date) {
    return '$place, a partir del $date';
  }

  @override
  String get homeRemove => 'Quitar lugar de casa';

  @override
  String get homeFromLabel => 'En casa a partir del';

  @override
  String get homeNeedPlace => 'Primero agregue el lugar de su casa.';

  @override
  String get whatsNewTitle => 'Nuevo: días por lugar';

  @override
  String whatsNewBody(String appName) {
    return '$appName ahora cuenta los días en Canadá, Estados Unidos, México y San Pedro y Miquelón, por provincia, territorio o estado si lo desea. Sus registros anteriores ahora son estancias en Estados Unidos, y ninguna cuenta de Estados Unidos cambió. En Configuración puede elegir los lugares y, si quiere, su casa.';
  }

  @override
  String get workHeading => 'Días trabajados';

  @override
  String get workSwitch => 'Registrar los días trabajados';

  @override
  String get workExplain =>
      'Opcional. Los días trabajados se llevan aparte de los días de presencia y nunca se deducen de ellos. No se piden salarios, horas ni datos del empleador.';

  @override
  String get workWeekdaysLabel => 'Días que trabaja normalmente';

  @override
  String get workCorrectDays => 'Corregir días sueltos';

  @override
  String workStayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días trabajados',
      one: '1 día trabajado',
      zero: 'Todavía no hay días trabajados',
    );
    return '$_temp0';
  }

  @override
  String get workCalendarHelp =>
      'Toque un día para marcarlo como trabajado o no trabajado.';

  @override
  String workDayWorked(String date) {
    return '$date: trabajado';
  }

  @override
  String workDayNotWorked(String date) {
    return '$date: no trabajado';
  }

  @override
  String get workDone => 'Listo';

  @override
  String get visitWorked => 'Trabajé allí ese día';

  @override
  String get tableWorked => 'Trabajados';

  @override
  String tableWorkedSemantics(String year, String last) {
    return 'trabajados: $year este año calendario, $last en los últimos 365 días';
  }

  @override
  String windowLastDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Últimos $days días',
      one: 'Solo hoy',
    );
    return '$_temp0';
  }

  @override
  String windowTwelveMonthsTo(String date) {
    return '12 meses hasta el $date';
  }

  @override
  String windowRange(String from, String to) {
    return 'Del $from al $to';
  }

  @override
  String tableExtraSemantics(String period, String days) {
    return '$period: $days';
  }

  @override
  String tableWorkedExtraSemantics(String period, String days) {
    return 'trabajados, $period: $days';
  }

  @override
  String get placesWindowLabel => 'Otro período';

  @override
  String get placesWindowNone => 'Ninguno';

  @override
  String get placesWindowRemove => 'Quitar el otro período';

  @override
  String get placesWindowLastDaysOption => 'Un número de días, hasta hoy';

  @override
  String get placesWindowTwelveMonthsOption => '12 meses hasta una fecha';

  @override
  String get placesWindowRangeOption => 'Fechas que usted elija';

  @override
  String get placesWindowDaysField =>
      'Número de días, contando hacia atrás desde hoy';

  @override
  String get placesWindowEndHelp => 'Último día de los 12 meses';

  @override
  String get placesWindowFromHelp => 'Primer día del período';

  @override
  String get placesWindowToHelp => 'Último día del período';

  @override
  String get placesWindowExplain =>
      'El otro período aparece en la fila de su lugar y en las de sus regiones, junto a este año y los últimos 365 días. Un período nunca pasa de hoy: para ver más adelante, abra “Explorar días y planes”.';

  @override
  String alertSummaryAt(String place, String summary) {
    return '$place: $summary';
  }

  @override
  String alertSummaryWorked(int threshold, int window) {
    return '$threshold días trabajados en los últimos $window días';
  }

  @override
  String get alertMeasureLabel => 'Qué contar';

  @override
  String get alertMeasurePresent => 'Días de presencia';

  @override
  String get alertMeasureWorked => 'Días trabajados';

  @override
  String alertNotificationWithPlace(String place, String body) {
    return '$place: $body';
  }

  @override
  String alertNotificationWorkedPlace(String place, String body) {
    return '$place, días trabajados: $body';
  }

  @override
  String rangeWorked(String days) {
    return 'Días trabajados: $days';
  }

  @override
  String get whatIfPlaceLabel => 'Lugar de esta estancia';

  @override
  String get filterTooltip => 'Filtrar estancias';

  @override
  String get filterYear => 'Año';

  @override
  String get filterAll => 'Todos';

  @override
  String filterShown(int shown, int total) {
    return 'Se muestran $shown de $total estancias';
  }

  @override
  String get filterClear => 'Quitar filtro';

  @override
  String get filterNone => 'Ninguna estancia coincide con este filtro.';

  @override
  String get filterApply => 'Mostrar';

  @override
  String get recordHeadingAll => 'Registro de presencia';

  @override
  String recordHeadingPlace(String place) {
    return 'Registro de presencia: $place';
  }

  @override
  String get recordSummaryTitleAll => 'Días de presencia (reales)';

  @override
  String recordCountedBy(String convention) {
    return 'Forma de contar: $convention';
  }

  @override
  String recordAssumedLine(String year, String last) {
    return 'Supuestos en casa, sin registrar: $year este año calendario, $last en los últimos 365 días';
  }

  @override
  String recordPlannedLine(String year, String days) {
    return 'Planeados para el resto de $year: $days';
  }

  @override
  String recordWorkedLine(String year, String last) {
    return 'Días trabajados: $year este año calendario, $last en los últimos 365 días';
  }

  @override
  String get recordVisit => 'Visita de un día';

  @override
  String get exportScopeHeading => 'Qué abarca el registro';

  @override
  String get exportScopeAll => 'Todos los lugares';

  @override
  String exportScopeOnly(String place) {
    return 'Solo $place';
  }

  @override
  String get exportIncludeWork =>
      'Agregar los días trabajados a esta exportación';

  @override
  String get exportIncludeWorkHelper =>
      'Se desactiva cada vez que abre esta pantalla: lo que una persona hace en un país puede influir en su derecho a estar allí.';

  @override
  String get exportPreviewHeading => 'Esta exportación contiene';

  @override
  String exportPreviewPlaces(String places) {
    return 'Lugares: $places';
  }

  @override
  String exportPreviewDates(String from, String to) {
    return 'Fechas: del $from al $to';
  }

  @override
  String exportPreviewStays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estancias',
      one: '1 estancia',
      zero: 'Ninguna estancia',
    );
    return '$_temp0';
  }

  @override
  String exportPreviewVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visitas de un día',
      one: '1 visita de un día',
      zero: 'Ninguna visita de un día',
    );
    return '$_temp0';
  }

  @override
  String exportPreviewNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los nombres de $count estancias',
      one: 'El nombre de 1 estancia',
      zero: 'Ningún nombre de estancia',
    );
    return '$_temp0';
  }

  @override
  String exportPreviewNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las notas de $count estancias',
      one: 'Las notas de 1 estancia',
      zero: 'Ninguna nota',
    );
    return '$_temp0';
  }

  @override
  String exportPreviewCrossings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los detalles de cruce de $count estancias',
      one: 'Los detalles de cruce de 1 estancia',
      zero: 'Ningún detalle de cruce',
    );
    return '$_temp0';
  }

  @override
  String get exportPreviewWorkYes => 'Días trabajados: incluidos';

  @override
  String get exportPreviewWorkNo => 'Días trabajados: no incluidos';

  @override
  String get exportPreviewHome =>
      'Días supuestos en casa: incluidos, se muestran aparte';

  @override
  String get exportFormatsHeading => 'Compartir o imprimir';

  @override
  String get exportAsLedger => 'Registro día por día (CSV)';

  @override
  String get referenceHowTitle => 'Cómo cuenta la app';

  @override
  String referenceHowBody(String appName) {
    return 'Cada estancia es en un solo lugar: un país, con provincia, territorio o estado si lo desea. Normalmente, una fecha cuenta en un lugar si usted estuvo allí en cualquier parte del día, así que el día en que cruza una frontera cuenta en los dos lugares. Para cualquier lugar puede elegir el fin del día. Los días sin estancia aparecen sin registrar, o como supuestos en casa si indicó su casa. $appName no aplica ninguna exclusión (tránsito, traslados diarios al trabajo, atención médica ni ninguna otra): dependen de circunstancias que la app no conoce.';
  }

  @override
  String referenceSptExclusions(String appName) {
    return 'La prueba publicada no cuenta algunos días, por ejemplo los de ciertas personas que viajan con regularidad desde Canadá o México para trabajar. $appName no aplica estas exclusiones: la cifra cuenta todos los días registrados.';
  }

  @override
  String get referenceTerritoriesTitle => 'Territorios de EE. UU.';

  @override
  String get referenceTerritoriesBody =>
      'Puerto Rico, las Islas Vírgenes de los Estados Unidos, Guam, Samoa Americana y las Islas Marianas del Norte se registran como lugares aparte. No forman parte de la cuenta de Estados Unidos: la prueba de presencia sustancial no los incluye.';

  @override
  String get referenceCanadaTaxTitle => 'Residencia presunta en Canadá';

  @override
  String get referenceCanadaTaxBody =>
      'Para la residencia presunta (“deemed residence”), la Agencia Tributaria de Canadá cuenta cada día o parte de un día en Canadá, que es como cuenta la app normalmente. Otras reglas canadienses pueden contar de otra manera.';

  @override
  String get referenceMexicoTitle => 'Días en México';

  @override
  String referenceMexicoBody(String appName) {
    return 'Las autoridades mexicanas fijan las reglas para visitantes, trabajadores y residentes en México. $appName puede contar los días por estado si usted los registra; consulte las reglas vigentes que le correspondan.';
  }

  @override
  String get referenceSpmTitle => 'Fuera del espacio Schengen';

  @override
  String referenceSpmBody(String appName) {
    return 'San Pedro y Miquelón es parte de Francia, pero está fuera del espacio Schengen y tiene sus propias reglas de entrada. $appName cuenta sus días por separado, nunca como días en la Francia metropolitana, que por ahora se registra como Otro lugar.';
  }

  @override
  String referenceSource(String source, String date) {
    return 'Fuente: $source. Consultada el $date.';
  }

  @override
  String get referenceSourceIrs =>
      'IRS, “Substantial Presence Test” (en inglés)';

  @override
  String get referenceSourceCra =>
      'Agencia Tributaria de Canadá, “Deemed residents of Canada” (en inglés)';

  @override
  String get referenceSourceTravel =>
      'Gobierno de Canadá, “Travel advice: Saint-Pierre-et-Miquelon” (en inglés)';

  @override
  String get referenceGeneralTitle => 'Todos los lugares';

  @override
  String get workPurposeLabel => 'Motivo de esta estancia';

  @override
  String get purposeNotSet => 'Sin indicar';

  @override
  String get purposePersonal => 'Personal';

  @override
  String get purposeWork => 'Trabajo';

  @override
  String get purposeTransit => 'Tránsito';

  @override
  String get purposeOther => 'Otro';

  @override
  String get workLabelField => 'Trabajo o contrato (opcional)';

  @override
  String whatIfStop(int number) {
    return 'Parada $number';
  }

  @override
  String get whatIfAddStop => 'Agregar una parada';

  @override
  String get whatIfRemoveStop => 'Quitar esta parada';

  @override
  String whatIfWorkedYear(String year, String date) {
    return 'Días trabajados, año calendario $year, hasta el $date';
  }

  @override
  String whatIfWorkedLast365(String date) {
    return 'Días trabajados, 365 días que terminan el $date';
  }

  @override
  String get lockSetting => 'Bloquear con rostro, huella o código';

  @override
  String lockSettingHelper(String appName) {
    return 'Pide el desbloqueo del propio teléfono cada vez que abre $appName. El teléfono hace la verificación; nada sale de él.';
  }

  @override
  String get lockUnavailable =>
      'Este teléfono no tiene configurado rostro, huella ni código.';

  @override
  String lockTitle(String appName) {
    return '$appName está bloqueada';
  }

  @override
  String get lockUnlock => 'Desbloquear';

  @override
  String lockReason(String appName) {
    return 'Desbloquear $appName';
  }

  @override
  String get lockFailed => 'No se desbloqueó. Puede intentarlo de nuevo.';

  @override
  String get recordJobLabel => 'Trabajo o contrato';

  @override
  String get recordVisitWorked => 'Trabajó allí';
}
