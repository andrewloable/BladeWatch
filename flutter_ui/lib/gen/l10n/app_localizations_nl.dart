// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get app_name => 'BladeWatch';

  @override
  String get accessibility_service_description =>
      'BladeWatch houdt de voertuigmonitoring actief in de achtergrond. Deze dienst leest of communiceert niet met de inhoud van het scherm.';

  @override
  String get action_cancel => 'Annuleren';

  @override
  String get action_clear_plain => 'Wissen';

  @override
  String get action_select_all => 'Selecteer alle';

  @override
  String get action_select_all_short => 'Alles';

  @override
  String get action_select => 'Selecteren';

  @override
  String get action_deselect_all => 'Alles deselecteren';

  @override
  String get action_delete => 'Verwijderen';

  @override
  String get action_done => 'KLAAR';

  @override
  String get action_remind_me_later => 'LATER HERINNEREN';

  @override
  String get action_retry => 'Opnieuw proberen';

  @override
  String get action_run => 'Uitvoeren';

  @override
  String get action_clear_output => 'Uitvoer wissen';

  @override
  String get cd_camera => 'Camera';

  @override
  String get cd_qr => 'QR';

  @override
  String get cd_qr_code => 'QR-code';

  @override
  String get cd_clear_logs => 'Logboek wissen';

  @override
  String get cd_expand_collapse => 'Uitklappen/Inklappen';

  @override
  String get cd_recording_status => 'Opnamestatus';

  @override
  String get cd_trip_tracking_status => 'Status van het volgen van reizen';

  @override
  String get cd_video_thumbnail => 'Videominiatuur';

  @override
  String get cd_play => 'Afspelen';

  @override
  String get cd_back => 'Terug';

  @override
  String get cd_play_pause => 'Afspelen/Pauzeren';

  @override
  String get cd_player_prev => 'Vorige opname';

  @override
  String get cd_player_next => 'Volgende opname';

  @override
  String get cd_player_maximize => 'Speler maximaliseren';

  @override
  String get cd_player_minimize => 'Volledig scherm sluiten';

  @override
  String get cd_delete => 'Verwijderen';

  @override
  String get cd_decrease => 'Verlagen';

  @override
  String get cd_increase => 'Verhogen';

  @override
  String get cd_expand => 'Uitklappen';

  @override
  String get cd_configure => 'Configureren';

  @override
  String get cd_download_log => 'Logboek downloaden';

  @override
  String get cd_reset => 'Resetten';

  @override
  String get cd_battery => 'Batterij';

  @override
  String get cd_step_completed => 'Stap voltooid';

  @override
  String get cd_permission_granted => 'Toestemming verleend';

  @override
  String get overlay_rec_inactive_label => 'REC';

  @override
  String get overlay_trip_inactive_label => 'TRIP';

  @override
  String get daemon_card_subprocesses => 'PROCESSEN';

  @override
  String get logs_panel_title => 'Boeken';

  @override
  String get url_connecting => 'Verbinding...';

  @override
  String get camera_selection_title => 'Camera Selectie';

  @override
  String get camera_selection_subtitle =>
      'Selecteer de bron van de panoramische camera';

  @override
  String get camera_current_auto => 'Huidig: Auto';

  @override
  String get camera_option_auto => 'Automatische (opstart detecteerbaar)';

  @override
  String get camera_option_0 => 'Camera 0 — Atto trimmen';

  @override
  String get camera_option_1 => 'Camera 1 — Seal (voorafgaande)';

  @override
  String get camera_option_2 => 'Camera 2';

  @override
  String get camera_option_3 => 'Camera 3';

  @override
  String get camera_option_4 => 'Camera 4';

  @override
  String get camera_option_5 => 'Camera 5';

  @override
  String get camera_selection_hint =>
      'Auto kiest bij elke opstart de juiste camera voor jouw uitvoering. Camera 1 = BYD Seal, Camera 0 = Atto-uitvoeringen. Start de cameraservice opnieuw na het wijzigen van de camera-ID om de instelling te activeren.';

  @override
  String get dashboard_qr_waiting => 'Wachtend op de tunnel...';

  @override
  String get dashboard_daemons_running_default => '0/5 actief';

  @override
  String get dashboard_regenerate_token => 'Token opnieuw genereren';

  @override
  String get cd_set_password => 'Eigen wachtwoord instellen';

  @override
  String get toast_password_save_failed =>
      'Wachtwoord opslaan mislukt — service niet gereed';

  @override
  String get setup_guide_title => 'Beginnen';

  @override
  String get setup_guide_subtitle =>
      'Drie snelle stappen om de beste ervaring te krijgen:';

  @override
  String get setup_step_one_label => '1';

  @override
  String get setup_step_two_label => '2';

  @override
  String get setup_step_three_label => '3';

  @override
  String get setup_language_title => 'Kies uw taal';

  @override
  String get setup_language_body =>
      'Standaard de taal van je head unit. Tik om een andere taal te kiezen voor de BladeWatch-app en de webtunnel.';

  @override
  String get setup_language_button => 'Kies taal';

  @override
  String get setup_autostart_title => 'Auto-Start-beperking uitschakelen';

  @override
  String get setup_autostart_body =>
      'Tik hieronder om BYD Auto-Start te openen en vink zowel BladeWatch als BladeWatch-service uit. Zonder dit start de opname niet wanneer je de auto aanzet — je moet de app dan elke keer openen. BYD wist dit bij elke installatie.';

  @override
  String get setup_autostart_button => 'BYD Auto-Start openen';

  @override
  String get setup_overlay_title => 'Laat het weergeven via andere apps toe';

  @override
  String get setup_overlay_body =>
      'Hiermee kan je een zwevende statusindicator tonen voor het opnemen en volgen van reizen bovenop andere apps.';

  @override
  String get setup_overlay_button => 'Overlay-instellingen openen';

  @override
  String get cd_close => 'Sluiten';

  @override
  String get language_picker_title => 'Taal';

  @override
  String language_picker_subtitle_fmt(Object arg1) {
    return '$arg1 beschikbare talen';
  }

  @override
  String get language_picker_subtitle_pending => 'Kies een taal';

  @override
  String get language_auto_title => 'Auto\'s';

  @override
  String language_auto_subtitle(Object arg1) {
    return 'Volgingssysteem · $arg1';
  }

  @override
  String get language_not_saved =>
      'Taal toegepast, maar niet opgeslagen — hij wordt hersteld bij het opnieuw starten.';

  @override
  String language_label_auto_fmt(Object arg1) {
    return '$arg1 · Automatisch';
  }

  @override
  String get adb_prompt => '\$';

  @override
  String get adb_command_hint => 'Voer een opdracht in…';

  @override
  String get adb_preset_commands_header => 'Vooraf ingestelde opdrachten';

  @override
  String get adb_output_header => 'Uitvoer';

  @override
  String get adb_output_ready => 'Klaar voor commando\'s...';

  @override
  String get adb_console_hero_title => 'ADB-console';

  @override
  String get adb_console_hero_subtitle =>
      'Run shell commando\'s op het apparaat';

  @override
  String get adb_console_unavailable_title => 'ADB is niet verbonden';

  @override
  String get adb_console_unavailable_body =>
      'Bij dit voertuig is de standaard ‘USB-foutopsporing’-schakelaar in Ontwikkelaarsopties alleen niet genoeg — de eigen draadloze ADB-instelling (netwerkfoutopsporing) van de hoofdeenheid moet ook aanstaan, en een systeemupdate kan deze resetten. Schakel draadloze ADB op de hoofdeenheid opnieuw in, of maak verbinding via USB.';

  @override
  String get adb_console_auth_pending_title => 'Wachten op goedkeuring';

  @override
  String get adb_console_auth_pending_body =>
      'Controleer op het scherm van de hoofdeenheid op de melding ‘USB-foutopsporing toestaan?’ en accepteer deze, probeer het daarna opnieuw.';

  @override
  String get performance_connecting => 'Verbinden met prestatiemonitor…';

  @override
  String get performance_hero_title => 'Systeemprestaties';

  @override
  String get performance_cpu_title => 'CPU';

  @override
  String get performance_cpu_system_usage => 'Systeemgebruik';

  @override
  String get performance_cpu_app_usage => 'App-gebruik';

  @override
  String get performance_frequency_label => 'Frequentie';

  @override
  String get performance_temperature_label => 'Temperatuur';

  @override
  String get performance_temperature_na => 'N/A';

  @override
  String get performance_memory_title => 'Geheugen';

  @override
  String get performance_usage_label => 'Gebruik';

  @override
  String get performance_memory_total => 'Totaal';

  @override
  String get performance_memory_used => 'Gebruikt';

  @override
  String get performance_memory_app => 'App';

  @override
  String get performance_gpu_title => 'GPU';

  @override
  String get performance_app_process_title => 'App-proces';

  @override
  String get performance_threads_label => 'Threads';

  @override
  String get performance_gc_cycles_label => 'GC-cycli';

  @override
  String get performance_open_fds_label => 'Open FD’s';

  @override
  String get performance_refreshing_footer => 'Elke 3 seconden vernieuwen';

  @override
  String get webview_loading => 'Het laden...';

  @override
  String get reset_title => 'Gegevens resetten';

  @override
  String get reset_subtitle => 'Verwijder de verzamelde gegevens per categorie';

  @override
  String get reset_warning =>
      'Dit kan niet ongedaan worden gemaakt. Opnames, ritten en batterijgeschiedenis worden permanent verwijderd.';

  @override
  String get reset_cat_trips => 'Ritten';

  @override
  String get reset_cat_trips_desc =>
      'Reisgeschiedenis, routes, wekelijkse/maandelijkse rollups';

  @override
  String get reset_cat_soc_history => 'Geschiedenis van SoC & 12V';

  @override
  String get reset_cat_soc_history_desc =>
      'SoC-monsters, oplaadsessies, spanningslogs';

  @override
  String get reset_cat_recordings => 'Opnames (video\'s)';

  @override
  String get reset_cat_recordings_desc => 'Alle MP4\'s in de opnamesmap';

  @override
  String get reset_cat_sentry_events => 'Bewakingsgebeurtenissen';

  @override
  String get reset_cat_sentry_events_desc =>
      'Clips van bewakingsgebeurtenissen en bijbehorende JSON-bestanden';

  @override
  String get reset_cat_proximity => 'Nabijheidsopnames';

  @override
  String get reset_cat_proximity_desc => 'Radar-getriggered event MP4\'s';

  @override
  String get reset_cat_trip_files => 'Telemetriebestanden van de reis';

  @override
  String get reset_cat_trip_files_desc => 'Telemetrie per reis JSON op schijf';

  @override
  String get recording_lib_chip_any => 'Alle';

  @override
  String get recording_lib_chip_person => 'Persoon';

  @override
  String get recording_lib_chip_vehicle => 'Voertuig';

  @override
  String get recording_lib_chip_bike => 'Fiets';

  @override
  String get recording_lib_chip_animal => 'Dieren';

  @override
  String get recording_lib_chip_alert => 'Waarschuwing';

  @override
  String get recording_lib_chip_critical => 'Kritiek';

  @override
  String get recording_lib_selected_count_zero => '0 geselecteerd';

  @override
  String get recording_lib_no_recordings => 'Geen opnames';

  @override
  String get recording_lib_filter_button => 'Filter';

  @override
  String recording_lib_filter_button_active(Object arg1) {
    return 'Filter · $arg1';
  }

  @override
  String get recording_lib_filter_sheet_title => 'Opnames filteren';

  @override
  String get recording_lib_filter_apply => 'Toepassen';

  @override
  String get recording_lib_filter_reset => 'Resetten';

  @override
  String get recording_lib_filter_section_what => 'Wat';

  @override
  String get recording_lib_filter_section_severity => 'Ernst';

  @override
  String get recording_lib_filter_section_type => 'Type';

  @override
  String get recording_lib_chip_type_normal => 'Normaal';

  @override
  String get recording_lib_chip_type_proximity => 'Nabijheid';

  @override
  String get recording_lib_date_today => 'Vandaag';

  @override
  String get recording_lib_date_yesterday => 'Gisteren';

  @override
  String recording_lib_clip_count(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 clips',
      one: '$arg1 clip',
    );
    return '$_temp0';
  }

  @override
  String get recording_lib_pick_date => 'Kies een datum';

  @override
  String get recording_lib_date_all_days => 'Alle dagen';

  @override
  String get recording_lib_type_all => 'Alle';

  @override
  String get cd_clear_date_filter => 'Toon alle dagen';

  @override
  String get recording_lib_section_morning => 'Ochtend';

  @override
  String get recording_lib_section_afternoon => 'Middag';

  @override
  String get recording_lib_section_evening => 'Avond';

  @override
  String get recording_lib_section_night => 'Nacht';

  @override
  String get cd_previous_day => 'Vorige dag';

  @override
  String get cd_next_day => 'Volgende dag';

  @override
  String get cd_open_filters => 'Filters openen';

  @override
  String get cd_clear_filter => 'Filter wissen';

  @override
  String get player_title_recording => 'Opname';

  @override
  String get player_time_zero => '0:00';

  @override
  String get player_time_separator => ' / ';

  @override
  String get daemon_name_camera => 'Cameraservice';

  @override
  String get daemon_name_surveillance => 'Bewakingsservice';

  @override
  String get daemon_name_acc => 'ACC-bewaking';

  @override
  String get daemons_hero_title => 'Achtergronddiensten';

  @override
  String get daemons_count_pending => 'Services laden…';

  @override
  String daemons_count_fmt(Object arg1, Object arg2) {
    return '$arg1 van $arg2 aan het draaien';
  }

  @override
  String get battery_health_title => 'Batterijgezondheid';

  @override
  String get battery_health_unavailable => 'Niet beschikbaar';

  @override
  String get battery_health_unavailable_desc =>
      'Schatting van de batterijconditie is niet beschikbaar.';

  @override
  String soh_dialog_calibration_format(Object arg1, Object arg2) {
    return '$arg1% op $arg2';
  }

  @override
  String get dialog_ok => 'OK';

  @override
  String recordings_deleted_count(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: 'Verwijderde opnames van $arg1',
      one: 'Verwijderde opname van $arg1',
    );
    return '$_temp0';
  }

  @override
  String delete_recordings_title(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: 'Verwijder $arg1-opnames',
      one: '$arg1 opname verwijderen',
    );
    return '$_temp0';
  }

  @override
  String delete_recordings_message(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other:
          'Hiermee worden $arg1 opnames permanent verwijderd. Dit kan niet ongedaan worden gemaakt.',
      one:
          'Hiermee wordt $arg1 opname permanent verwijderd. Dit kan niet ongedaan worden gemaakt.',
    );
    return '$_temp0';
  }

  @override
  String toast_app_up_to_date(Object arg1) {
    return 'App is up-to-date (v$arg1)';
  }

  @override
  String get toast_storage_permission_required =>
      'Voor opnames vereiste opslagtoestemmingen';

  @override
  String get toast_url_copied_short => 'URL gekopieerd!';

  @override
  String get toast_camera_set_to_auto => 'Camera ingesteld op Auto';

  @override
  String get toast_failed_to_save_short => 'Niet gespaard';

  @override
  String toast_failed_with_message(Object arg1) {
    return 'Niet geslaagd: $arg1';
  }

  @override
  String toast_camera_id_set(Object arg1) {
    return 'Camera $arg1 ingesteld — volgende ACC-cyclus';
  }

  @override
  String get toast_clearing_camera_config => 'Ik maak de camera config...';

  @override
  String get toast_restarting_camera_daemon =>
      'Cameraservice opnieuw starten...';

  @override
  String get toast_camera_daemon_restarting =>
      'Cameraservice wordt opnieuw gestart met volledige sonde';

  @override
  String get toast_camera_restart_failed =>
      'Configuratie gewist, maar service opnieuw starten mislukt. Start handmatig opnieuw.';

  @override
  String toast_failed_with_message_x(Object arg1) {
    return 'Niet gelukt: $arg1';
  }

  @override
  String get toast_select_at_least_one_category =>
      'Selecteer ten minste één categorie';

  @override
  String toast_reset_failed_with_error(Object arg1) {
    return 'Niet ingesteld: $arg1';
  }

  @override
  String toast_traffic_monitor_changing(Object arg1) {
    return '$arg1 verkeersmonitor...';
  }

  @override
  String get dialog_close => 'Sluiten';

  @override
  String get dialog_reset => 'Resetten';

  @override
  String get dialog_delete => 'Verwijderen';

  @override
  String get dialog_save => 'Opslaan';

  @override
  String get dialog_enable => 'Inschakelen';

  @override
  String get dialog_disable => 'Uitschakelen';

  @override
  String get dialog_keep_enabled => 'Ingeschakeld laten';

  @override
  String get dialog_keep_disabled => 'Uitgeschakeld laten';

  @override
  String get dialog_regenerate => 'Opnieuw genereren';

  @override
  String get dialog_reset_selected => 'Selectie resetten';

  @override
  String get dialog_reset_following_title => 'Het volgende resetten?';

  @override
  String dialog_reset_following_message(Object arg1) {
    return 'Dit kan niet ongedaan worden gemaakt.\n\n$arg1';
  }

  @override
  String get dialog_reset_complete_title => 'Resetten voltooid';

  @override
  String get dialog_traffic_cannot_check_title =>
      'Kan de status niet controleren';

  @override
  String get dialog_traffic_cannot_check_message =>
      'ADB is niet verbonden en de app kon niet automatisch opnieuw verbinden.\n\nOp dit voertuig is de gebruikelijke \"USB-foutopsporing\"-schakelaar in Ontwikkelaarsopties niet voldoende — de eigen instelling voor draadloze ADB (netwerkfoutopsporing) van de hoofdunit moet ook aanstaan, en een systeemupdate kan deze uitschakelen. Schakel draadloze ADB opnieuw in op de hoofdunit, of maak verbinding via USB.\n\nDe status wordt automatisch bijgewerkt zodra er verbinding is.';

  @override
  String get dialog_traffic_disable_title =>
      'BYD Traffic Monitor uitschakelen?';

  @override
  String get dialog_traffic_disable_message =>
      'De BYD Traffic Monitor (com.byd.trafficmonitor) is een ingebouwde systeem-app die doorlopend de verkeerssituatie op de achtergrond volgt.\n\nWaarom uitschakelen?\n\n• Verbruikt mobiele data (ook geparkeerd)\n• Gebruikt CPU en accu op de achtergrond\n• Niet nodig als je een aparte navigatie-app gebruikt\n• Kan het netwerkgebruik van de dashcam verstoren\n\nUitschakelen is veilig: het raakt alleen de ingebouwde verkeerslaag op de kaart. Navigatie, Bluetooth en alle andere autofuncties blijven ongewijzigd.\n\nNa het uitschakelen is een harde herstart nodig (houd de knop op de middenconsole 5 seconden ingedrukt).';

  @override
  String get dialog_traffic_enable_title =>
      'BYD-verkeersmonitor weer ingeschakeld?';

  @override
  String get dialog_traffic_enable_message =>
      'De BYD Traffic Monitor is momenteel uitgeschakeld.\n\nHet opnieuw inzetten herstelt de ingebouwde verkeersoverlay op de navigatiekaart. Merk op dat het in de achtergrond wordt uitgevoerd en mobiele gegevens verbruikt.\n\nEen harde herstart is nodig na het inzetten (houd de centrale console knop 5 seconden).';

  @override
  String dialog_traffic_status_title(Object arg1) {
    return 'Verkeersmonitor $arg1';
  }

  @override
  String get dialog_traffic_reboot_message =>
      'De wijziging is toegepast. Doe nu een harde herstart: druk op en hou de centrale console knop voor 5 seconden vast.';

  @override
  String get traffic_monitor_loading => 'Verkeersmonitor: Controleer...';

  @override
  String get traffic_monitor_tap_to_check =>
      'Verkeersmonitor (klik om te controleren)';

  @override
  String get reset_label_trips => 'Ritten';

  @override
  String get reset_label_soc_history => 'SoC + 12V geschiedenis';

  @override
  String get reset_label_recordings => 'Opnames';

  @override
  String get reset_label_sentry_events => 'Bewakingsgebeurtenissen';

  @override
  String get reset_label_proximity => 'Nabijheidsopnames';

  @override
  String get reset_label_trip_files => 'Telemetriebestanden van de reis';

  @override
  String get dialog_regenerate_token_title => 'Token opnieuw genereren';

  @override
  String get dialog_regenerate_token_message =>
      'Hiermee wordt het huidige token ongeldig. Alle actieve sessies worden afgemeld. Doorgaan?';

  @override
  String get toast_token_regenerated_logged_out =>
      'Nieuw token gegenereerd. Alle sessies zijn afgemeld.';

  @override
  String get toast_token_regenerated_restart =>
      'Token opnieuw gegenereerd. Services moeten mogelijk opnieuw worden gestart.';

  @override
  String get toast_token_regenerated_no_notify =>
      'Token opnieuw gegenereerd. Kon achtergrondservice niet informeren.';

  @override
  String get toast_token_regenerated => 'Teken geregenereerd';

  @override
  String get dashboard_waiting_url => 'Wachtend op tunnel URL...';

  @override
  String dashboard_daemons_running(Object arg1, Object arg2) {
    return '$arg1/$arg2 actief';
  }

  @override
  String get clip_label_access_code => 'Toegangscode';

  @override
  String get clip_label_url => 'URL';

  @override
  String toast_no_config_needed(Object arg1) {
    return 'Geen configuratie nodig voor $arg1';
  }

  @override
  String get toast_token_cannot_be_empty => 'De token mag niet leeg zijn';

  @override
  String toast_fetching_log(Object arg1) {
    return '$arg1 log halen...';
  }

  @override
  String get toast_log_empty_or_missing =>
      'Logbestand is leeg of niet gevonden';

  @override
  String get toast_log_empty => 'Logbestand is leeg';

  @override
  String toast_log_save_failed(Object arg1) {
    return 'Het log niet opgeslagen: $arg1';
  }

  @override
  String get toast_log_not_found => 'Logbestand niet gevonden of onleesbaar';

  @override
  String log_share_title(Object arg1, Object arg2) {
    return '$arg1-logboek - $arg2';
  }

  @override
  String log_share_chooser(Object arg1) {
    return 'Deel $arg1 Log';
  }

  @override
  String log_header_title(Object arg1) {
    return '=== $arg1-logboek ===';
  }

  @override
  String log_header_source(Object arg1) {
    return 'Bron: $arg1';
  }

  @override
  String log_header_exported(Object arg1) {
    return 'Export: $arg1';
  }

  @override
  String log_header_truncated(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other:
          'LET OP: logbestand ingekort tot de laatste 10000 regels (totaal: $arg1 regels)',
      one:
          'LET OP: logbestand ingekort tot de laatste 10000 regels (totaal: $arg1 regel)',
    );
    return '$_temp0';
  }

  @override
  String toast_cannot_play_video(Object arg1) {
    return 'Kan geen video afspelen: $arg1';
  }

  @override
  String get dialog_delete_recording_title => 'Opname verwijderen';

  @override
  String dialog_delete_recording_message(Object arg1) {
    return '$arg1 verwijderen?\nDit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get toast_recording_deleted => 'Opname verwijderd';

  @override
  String get toast_recording_delete_failed =>
      'Het is niet gelukt de opname te verwijderen';

  @override
  String toast_batch_delete_partial(Object arg1, Object arg2) {
    return '$arg1 verwijderd, $arg2 mislukt';
  }

  @override
  String get play_with_chooser => 'Speel met';

  @override
  String setup_version_banner(Object arg1) {
    return 'Updated to v$arg1 — herbevestigen autostart, BYD verwijdert het bij elke installatie';
  }

  @override
  String get setup_overlay_already_granted => 'Al toegekend';

  @override
  String camera_current_manual(Object arg1) {
    return 'Stroom: camera $arg1 (handleiding)';
  }

  @override
  String get camera_current_auto_label => 'Huidig: Auto';

  @override
  String get soh_estimation_active => 'Schatting actief';

  @override
  String get soh_oem_readout =>
      'SOH-uitlezing voertuig — wacht op berekende schatting';

  @override
  String get soh_nominal_baseline =>
      'Nominale referentie — wacht op betrouwbare SOH-gegevens';

  @override
  String get soh_no_estimate_yet => 'Nog geen schatting — wacht op gegevens';

  @override
  String recording_lib_selected_count(Object arg1) {
    return '$arg1 geselecteerd';
  }

  @override
  String get video_player_playback_error => 'Afspelenfout';

  @override
  String get video_player_no_events => 'Geen gebeurtenissen';

  @override
  String get daemon_configuration_required => 'Vereiste configuratie';

  @override
  String daemon_configuration_message(Object arg1) {
    return '$arg1';
  }

  @override
  String get nav_page_video_player => 'Video-speler';

  @override
  String get status_overlay_notif_title => 'BladeWatch Status';

  @override
  String get status_overlay_notif_text => 'Statusoverlay actief';

  @override
  String get rail_dashboard => 'Dashboard';

  @override
  String get rail_live => 'Live';

  @override
  String get rail_recordings => 'Opnames';

  @override
  String get rail_vehicle => 'Voertuig';

  @override
  String get rail_trips => 'Ritten';

  @override
  String get rail_location => 'Locatie';

  @override
  String get rail_diagnostics => 'Diagnostiek';

  @override
  String get rail_settings => 'Instellingen';

  @override
  String get settings_section_appearance => 'Uiterlijk';

  @override
  String get settings_section_recording => 'Opname';

  @override
  String get settings_section_surveillance => 'Bewaking';

  @override
  String get settings_section_daemons => 'Services';

  @override
  String get settings_section_privacy => 'Privacy & gegevens';

  @override
  String get settings_section_trips => 'Ritten';

  @override
  String get settings_section_trips_subtitle =>
      'Kostentarieven, afstandseenheid en waar ritten worden opgeslagen';

  @override
  String get settings_section_overlay => 'Statusoverlay';

  @override
  String get settings_overlay_subtitle =>
      'Kies welke segmenten van de drijvende statuspil zichtbaar blijven.';

  @override
  String get settings_overlay_camera_title => 'Camera-indicator';

  @override
  String get settings_overlay_camera_subtitle =>
      'Toon het REC / PROX- badge terwijl de opname actief is.';

  @override
  String get settings_overlay_trip_title => 'Indiceert Trip';

  @override
  String get settings_overlay_trip_subtitle =>
      'Toon het TRIP-badge terwijl de ontdekking van reizen loopt.';

  @override
  String get settings_section_about => 'Over';

  @override
  String get settings_subrail_overline => 'Instellingen';

  @override
  String get cd_settings_subrail => 'Instellingen-subbalk';

  @override
  String get settings_privacy_title => 'Privacy & gegevens';

  @override
  String get settings_privacy_body =>
      'Reset wist de opname-index, gecachte inloggegevens, servicestatus en voorkeuren op het apparaat. Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get settings_privacy_restore_head_unit =>
      'Instellingen van het hoofdscherm herstellen';

  @override
  String get settings_privacy_restore_head_unit_desc =>
      'Gebruik dit voordat je BladeWatch verwijdert. Zet de instellingen voor wakker blijven, wifi-slaapstand, Doze en toegankelijkheid terug. BladeWatch past ze opnieuw toe bij de volgende start.';

  @override
  String settings_privacy_restore_head_unit_unknown(Object keys) {
    return 'Oorspronkelijke waarde onbekend, ongewijzigd gelaten: $keys';
  }

  @override
  String get settings_about_title => 'Over BladeWatch';

  @override
  String get settings_about_version_label => 'Versie';

  @override
  String get settings_about_package_label => 'Bouwen';

  @override
  String get settings_about_support_section =>
      'Aangedreven door mensen als jij.';

  @override
  String get settings_about_support_share_title =>
      'Vertel het een andere eigenaar';

  @override
  String get settings_about_support_share_value =>
      'Elke gedeelde link helpt een andere eigenaar van BYD om BladeWatch te ontdekken.';

  @override
  String get settings_about_support_share_message =>
      'Bekijk BladeWatch — open source surveillance & dashcam voor BYD: https://bladewatch-5lc.pages.dev/';

  @override
  String get settings_about_support_share_chooser => 'Deel BladeWatch';

  @override
  String get settings_about_open_link_failed => 'Ik kon de link niet openen.';

  @override
  String settings_about_open_link_copied(Object arg1) {
    return 'Geen browser gevonden. URL gekopieerd: $arg1';
  }

  @override
  String get settings_about_support_kofi_title =>
      'Brandstof voor de volgende release';

  @override
  String get settings_about_support_kofi_value =>
      'Een koffie op Ko-Fi houdt de late-night commits aan de komst.';

  @override
  String get settings_about_support_kofi_url => 'https://ko-fi.com/E1E71XALHX';

  @override
  String get settings_about_license_title => 'Vergunning';

  @override
  String get settings_about_license_value =>
      'MIT — open source. Tik om de volledige tekst te bekijken.';

  @override
  String get settings_about_source_title => 'Broncode';

  @override
  String get settings_about_source_value =>
      'Github.com/yash-srivastava/BladeWatch-release';

  @override
  String get settings_about_license_url =>
      'https://github.com/yash-srivastava/BladeWatch-release/blob/main/LICENSE';

  @override
  String get settings_about_source_url =>
      'https://github.com/yash-srivastava/BladeWatch-release';

  @override
  String get settings_about_star_title => 'Geef een op GitHub';

  @override
  String get settings_about_star_value => 'Het duurt even, het betekent veel.';

  @override
  String get settings_about_star_url =>
      'https://github.com/yash-srivastava/BladeWatch-release';

  @override
  String get settings_about_thanks_title => 'Met dank aan';

  @override
  String get settings_about_thanks_subtitle =>
      'Gebouwd met hulp van bijdragers en ondersteuners.';

  @override
  String get settings_about_contributors_title => 'Bijdragers';

  @override
  String get settings_about_supporters_title => 'Ondersteuners';

  @override
  String get settings_about_thanks_empty =>
      'De lijst vult zich naarmate mensen meedoen.';

  @override
  String get settings_theme_label => 'Thema';

  @override
  String get settings_theme_auto => 'Automatisch (systeem volgen)';

  @override
  String get settings_theme_light => 'Licht';

  @override
  String get settings_theme_dark => 'Donker';

  @override
  String get settings_language_label => 'Taal';

  @override
  String get settings_drive_side_label => 'Navigatiezijde';

  @override
  String get settings_drive_side_subtitle =>
      'Kies aan welke kant van het scherm het navigatiemenu verschijnt.';

  @override
  String get settings_drive_side_left => 'Links';

  @override
  String get settings_drive_side_left_hint => 'LHD · standaard';

  @override
  String get settings_drive_side_right => 'Rechts';

  @override
  String get settings_drive_side_right_hint => 'RHD-voertuigen';

  @override
  String get settings_drive_side_auto => 'Automatisch';

  @override
  String get settings_drive_side_auto_hint => 'Detecteren via voertuig';

  @override
  String get settings_drive_side_caption_left => 'Navigatie links';

  @override
  String get settings_drive_side_caption_right => 'Navigatie rechts';

  @override
  String get settings_drive_side_caption_auto_left =>
      'Auto — voertuig meldt linksgestuurd';

  @override
  String get settings_drive_side_caption_auto_right =>
      'Auto — voertuig meldt rechtsgestuurd';

  @override
  String get settings_drive_side_caption_auto_unknown =>
      'Auto — voertuig niet beschikbaar, links wordt gebruikt';

  @override
  String get recordings_title => 'Opnames';

  @override
  String get recordings_segment_dashcam => 'Dashcam';

  @override
  String get recordings_segment_surveillance => 'Bewaking';

  @override
  String get recordings_action_settings => 'Instellingen';

  @override
  String recordings_summary_format(Object arg1, Object arg2, Object arg3) {
    return '$arg1 vandaag · $arg2 totaal · $arg3';
  }

  @override
  String recordings_segment_dashcam_count(Object arg1) {
    return 'Dashcam · $arg1';
  }

  @override
  String recordings_segment_surveillance_count(Object arg1) {
    return 'Bewaking · $arg1';
  }

  @override
  String get recordings_summary_pending => '—';

  @override
  String get recordings_preview_placeholder_title => 'Selecteer een opname';

  @override
  String get recordings_preview_placeholder_body =>
      'Tik op elk item aan de linkerkant om het te spelen.';

  @override
  String get diagnostics_section_adb_console => 'ADB-console';

  @override
  String get diagnostics_section_traffic => 'Verkeersmonitor';

  @override
  String get diagnostics_section_camera_probe => 'Camera-controle';

  @override
  String get diagnostics_section_battery => 'Batterijgezondheid';

  @override
  String get diagnostics_section_performance => 'Prestaties';

  @override
  String get diagnostics_hero_title => 'Diagnostiek van het systeem';

  @override
  String get diagnostics_hero_subtitle =>
      'Live gezondheid, logs, en sondes voor het apparaat.';

  @override
  String get diagnostics_health_clear => 'Alles in orde';

  @override
  String get diagnostics_health_section => 'Gezondheid';

  @override
  String get diagnostics_health_network => 'Netwerk';

  @override
  String get diagnostics_health_storage => 'Opslag';

  @override
  String get diagnostics_health_camera => 'Camera';

  @override
  String get diagnostics_health_battery => 'Batterij';

  @override
  String get diagnostics_metric_pending => '—';

  @override
  String get diagnostics_metric_online => 'Online';

  @override
  String diagnostics_network_data_usage_line(Object arg1) {
    return '$arg1 deze maand';
  }

  @override
  String get diagnostics_tunnel_state_online => 'Online';

  @override
  String get diagnostics_tunnel_state_offline => 'Offline';

  @override
  String get diagnostics_tunnel_state_connecting => 'Verbinding';

  @override
  String get diagnostics_network_mobile => 'Mobiel';

  @override
  String get diagnostics_network_ethernet => 'Ethernet';

  @override
  String get diagnostics_network_offline => 'Offline';

  @override
  String diagnostics_storage_used_line(num arg1, Object arg2) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 clips · $arg2 gebruikt',
      one: '$arg1 clip · $arg2 gebruikt',
    );
    return '$_temp0';
  }

  @override
  String diagnostics_storage_free_line(Object arg1) {
    return '$arg1 vrij';
  }

  @override
  String get diagnostics_logs_card_title => 'Live evenementen log';

  @override
  String get diagnostics_logs_card_subtitle =>
      'Streaming-output van de uitgevoerde diensten.';

  @override
  String get diagnostics_tools_section => 'Hulpmiddelen';

  @override
  String get diagnostics_traffic_subtitle => 'Bekijk de live netwerk doorvoer.';

  @override
  String get diagnostics_camera_probe_subtitle =>
      'Controleer de aangesloten camera-stromen.';

  @override
  String get diagnostics_adb_subtitle => 'Open de terminal op het apparaat.';

  @override
  String get diagnostics_battery_subtitle =>
      'Controleer cel SOH en pak statistieken.';

  @override
  String get diagnostics_settings_subtitle => 'Appvoorkeuren, thema en taal.';

  @override
  String get settings_action_reset_data => 'Gegevens resetten…';

  @override
  String get cd_brand_logo => 'BladeWatch';

  @override
  String get dashboard_hero_headline => 'Op wacht';

  @override
  String get dashboard_subtitle_all_systems => 'Alle systemen online';

  @override
  String dashboard_subtitle_some_offline(Object arg1, Object arg2) {
    return '$arg1 van $arg2 diensten online';
  }

  @override
  String get dashboard_subtitle_no_tunnel => 'Afgelegen toegang offline';

  @override
  String get dashboard_metric_recordings => 'Opnames van vandaag';

  @override
  String get dashboard_metric_storage => 'Gebruikte opslag';

  @override
  String get dashboard_metric_tunnel => 'Externe toegang';

  @override
  String get dashboard_metric_services => 'Achtergronddiensten';

  @override
  String get dashboard_metric_value_pending => '—';

  @override
  String get dashboard_metric_vehicle => 'Voertuig';

  @override
  String get dashboard_chip_recording_active => 'Opname bezig';

  @override
  String get dashboard_chip_recording_idle => 'Inactief';

  @override
  String get dashboard_vehicle_tap_to_set => 'Tik om in te stellen';

  @override
  String dashboard_vehicle_summary(Object arg1, Object arg2) {
    return '$arg1 kWh · $arg2';
  }

  @override
  String get vehicle_dialog_title => 'Batterijcapaciteit instellen';

  @override
  String get vehicle_dialog_model_label => 'Model';

  @override
  String get vehicle_dialog_save => 'Opslaan';

  @override
  String get settings_recording_tab_status => 'Status';

  @override
  String get settings_recording_tab_capture => 'Vastleggen';

  @override
  String get settings_recording_tab_quality => 'Kwaliteit';

  @override
  String get settings_recording_tab_storage => 'Opslag';

  @override
  String get settings_recording_status_title => 'Opnamestatus';

  @override
  String get settings_recording_status_current_state => 'Huidige status';

  @override
  String get settings_recording_status_today_count => 'Opnamen vandaag';

  @override
  String get settings_recording_mode_title => 'Opnamemodus (ACC AAN)';

  @override
  String get settings_recording_mode_description =>
      'Kies wanneer de dashcam moet opnemen tijdens het rijden.';

  @override
  String get settings_recording_mode_none_label => 'Geen (standaard)';

  @override
  String get settings_recording_mode_none_desc =>
      'Geen opname — bewaking blijft werken';

  @override
  String get settings_recording_mode_continuous_label => 'Continu';

  @override
  String get settings_recording_mode_continuous_desc =>
      'Altijd opnemen tijdens het rijden';

  @override
  String get settings_recording_mode_drive_label => 'Rijmodus';

  @override
  String get settings_recording_mode_drive_desc =>
      'Alleen opnemen als het voertuig rijdt';

  @override
  String get settings_recording_mode_proximity_label => 'Nabijheidsbewaking';

  @override
  String get settings_recording_mode_proximity_desc =>
      'Opnemen wanneer beweging wordt gedetecteerd';

  @override
  String get settings_recording_limit_title => 'Opnamelimiet';

  @override
  String get settings_recording_limit_description =>
      'Maximale lengte per bestand. Opnamen worden bij dit interval in nieuwe bestanden gesplitst.';

  @override
  String settings_recording_limit_minutes(Object arg1) {
    return '$arg1 min';
  }

  @override
  String get settings_recording_priority_title => 'Opnameprioriteit';

  @override
  String get settings_recording_priority_description =>
      'Hoe opname omgaat met een plotseling stroomverlies.';

  @override
  String get settings_recording_priority_performance_label => 'Prestaties';

  @override
  String get settings_recording_priority_performance_desc =>
      'Gebruikt minder CPU. Als de stroom abrupt wordt onderbroken, kan het huidige opnamesegment (tot uw opnamelimiet) verloren gaan.';

  @override
  String get settings_recording_priority_reliability_label => 'Betrouwbaarheid';

  @override
  String get settings_recording_priority_reliability_desc =>
      'Gebruikt iets meer CPU om vaker op te slaan. Als de stroom abrupt wordt onderbroken, gaat er maximaal ongeveer een minuut verloren.';

  @override
  String get settings_recording_overlay_fields_title => 'Overlayvelden';

  @override
  String get settings_recording_overlay_fields_description =>
      'Kies wat wordt weergegeven in de ingebrande overlay bij doorlopende opnamen.';

  @override
  String get settings_recording_overlay_field_speed => 'Snelheid';

  @override
  String get settings_recording_overlay_field_gear => 'Versnelling';

  @override
  String get settings_recording_overlay_field_turn_signal_left =>
      'Linker richtingaanwijzer';

  @override
  String get settings_recording_overlay_field_turn_signal_right =>
      'Rechter richtingaanwijzer';

  @override
  String get settings_recording_overlay_field_brake_pedal => 'Rempedaal';

  @override
  String get settings_recording_overlay_field_accel_pedal => 'Gaspedaal';

  @override
  String get settings_recording_overlay_field_seatbelt_driver =>
      'Veiligheidsgordel bestuurder';

  @override
  String get settings_recording_overlay_field_seatbelt_passenger =>
      'Veiligheidsgordel passagier';

  @override
  String get settings_recording_overlay_field_timestamp => 'Datum en tijd';

  @override
  String get settings_recording_quality_title => 'Opnamekwaliteit';

  @override
  String get settings_recording_storage_title => 'Opnameopslag';

  @override
  String get settings_recording_storage_confirm_title => 'Opnames verwijderen?';

  @override
  String settings_recording_storage_confirm_message(num arg1, Object arg2) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: 'Dit verwijdert $arg1 opnames ($arg2).',
      one: 'Dit verwijdert $arg1 opname ($arg2).',
    );
    return '$_temp0';
  }

  @override
  String get settings_recording_storage_confirm_unknown_title =>
      'Gevolg onbekend';

  @override
  String get settings_recording_storage_confirm_unknown_message =>
      'Kon niet bepalen wat deze wijziging zou verwijderen. Het verlagen van de limiet kan bestaande opnames verwijderen.';

  @override
  String get settings_recording_storage_location_label => 'Opslaglocatie';

  @override
  String get settings_recording_storage_internal => 'Intern';

  @override
  String get settings_recording_storage_sd_card => 'SD-kaart';

  @override
  String get settings_recording_storage_sd_card_na => 'SD-kaart (n.v.t.)';

  @override
  String get settings_recording_storage_sd_mount_failed_title =>
      'SD-kaart is niet aangekoppeld';

  @override
  String get settings_recording_storage_limit_label =>
      'Opslaglimiet — verwijdert automatisch de oudste bij bereiken';

  @override
  String get settings_recording_storage_usage_label => 'Opslaggebruik';

  @override
  String get settings_recording_storage_files_label => 'Bestanden';

  @override
  String settings_recording_storage_usage(Object arg1, Object arg2) {
    return '$arg1 gebruikt / limiet $arg2';
  }

  @override
  String settings_recording_storage_files(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 opnamen',
      one: '$arg1 opname',
    );
    return '$_temp0';
  }

  @override
  String get settings_recording_storage_path_label => 'Pad';

  @override
  String get settings_recording_storage_sd_free_label => 'Vrij op SD-kaart';

  @override
  String get settings_recording_storage_internal_free_label => 'Vrij intern';

  @override
  String get settings_recording_format_title => 'Externe schijf formatteren';

  @override
  String get settings_recording_format_warning =>
      'Wist ALLE gegevens op de SD-kaart of USB-schijf permanent.';

  @override
  String get settings_recording_format_confirm =>
      'Tik nogmaals — ALLE gegevens worden GEWIST';

  @override
  String get settings_recording_format_running =>
      'Bezig met formatteren… even geduld';

  @override
  String get settings_recording_format_button => 'SD-kaart / USB formatteren';

  @override
  String get settings_recording_format_no_drive =>
      'Geen verwisselbare schijf gevonden';

  @override
  String settings_recording_format_success(Object arg1) {
    return 'Formatteren gelukt. Nieuw pad: $arg1';
  }

  @override
  String get settings_recording_sync_title => 'Databasecatalogus';

  @override
  String get settings_recording_sync_description =>
      'Stem de opname-index af op de bestanden op schijf.';

  @override
  String get settings_recording_sync_running => 'Bezig met synchroniseren…';

  @override
  String get settings_recording_sync_button => 'Database synchroniseren';

  @override
  String settings_recording_sync_success(Object arg1, Object arg2) {
    return 'Gesynchroniseerd: +$arg1 -$arg2';
  }

  @override
  String get settings_recording_sync_in_progress =>
      'Synchronisatie is al bezig';

  @override
  String settings_recording_sync_failed(Object arg1) {
    return 'Synchronisatie mislukt: $arg1';
  }

  @override
  String get settings_recording_apply_button => 'Wijzigingen toepassen';

  @override
  String get settings_recording_dismiss => 'Sluiten';

  @override
  String settings_daemons_toggle_unsupported(Object arg1) {
    return '$arg1 starten/stoppen wordt nog niet ondersteund';
  }

  @override
  String dashboard_metric_storage_chip(Object arg1, Object arg2) {
    return '$arg1 gebruikt · $arg2 vrij';
  }

  @override
  String get dashboard_metric_storage_chip_pending => 'Opslag —';

  @override
  String get dashboard_tunnel_offline => 'Offline';

  @override
  String get dashboard_tunnel_online => 'Online';

  @override
  String get dashboard_tunnel_connecting => 'Verbinden…';

  @override
  String get dashboard_trips_this_week => 'Deze week';

  @override
  String dashboard_trips_distance_km(Object arg1) {
    return '$arg1 km';
  }

  @override
  String dashboard_trips_distance_mi(Object arg1) {
    return '$arg1 mi';
  }

  @override
  String dashboard_trips_duration(Object arg1) {
    return '$arg1';
  }

  @override
  String get dashboard_trips_label_trips => 'Ritten';

  @override
  String get dashboard_trips_label_distance => 'Afstand';

  @override
  String get dashboard_trips_label_time => 'Rijtijd';

  @override
  String get dashboard_week_battery => 'Accu';

  @override
  String get dashboard_week_elec_range => 'EV-bereik';

  @override
  String get dashboard_week_fuel => 'Brandstof';

  @override
  String get dashboard_week_fuel_range => 'Brandstofbereik';

  @override
  String get dashboard_trips_no_data => 'Deze week geen ritten geregistreerd';

  @override
  String get dashboard_trips_loading => 'Laden…';

  @override
  String get dashboard_trips_view_all => 'Alle ritten bekijken';

  @override
  String get dashboard_action_live => 'Livebeeld';

  @override
  String get dashboard_action_live_subtitle => 'Camerabeeld openen';

  @override
  String get dashboard_action_recordings => 'Opnames';

  @override
  String get dashboard_action_settings => 'Instellingen';

  @override
  String get dashboard_action_settings_subtitle => 'Voorkeuren en over';

  @override
  String get settings_hero_title => 'Instellingen';

  @override
  String get settings_hero_overline => 'Overdreven';

  @override
  String get settings_hero_subtitle =>
      'Opname, bewaking en gegevens op het apparaat afstemmen.';

  @override
  String get settings_overline_preferences => 'Voorbeelden';

  @override
  String get settings_overline_about_data => 'Over en DATA';

  @override
  String get settings_quick_theme_label => 'Thema';

  @override
  String get settings_quick_language_label => 'Taal';

  @override
  String get settings_section_recording_subtitle =>
      'Pre/post buffers, codec, opslaglimieten.';

  @override
  String get settings_section_surveillance_subtitle =>
      'Schema, bewegingsgevoeligheid, objectdetectie.';

  @override
  String get settings_section_daemons_subtitle =>
      'Toegang op afstand (Pear) en achtergrondservices.';

  @override
  String get settings_about_row_title => 'Over BladeWatch';

  @override
  String get settings_about_row_subtitle =>
      'Versie, licentie, ondersteuning ontwikkeling.';

  @override
  String get settings_reset_row_subtitle =>
      'Klaar opnames, gebeurtenissen of alle cache\'s.';

  @override
  String settings_footer_format(Object arg1, Object arg2) {
    return 'BladeWatch $arg1 · $arg2';
  }

  @override
  String get settings_appearance_subtitle =>
      'Thema, taal en visuele voorkeuren.';

  @override
  String get settings_theme_active_auto_caption =>
      'Automatisch volgt uw systeemthema.';

  @override
  String get settings_theme_active_light_caption =>
      'Het lichte thema staat altijd aan.';

  @override
  String get settings_theme_active_dark_caption =>
      'Het donkere thema staat altijd aan.';

  @override
  String settings_language_count_format(Object arg1, Object arg2) {
    return '$arg1 van $arg2 talen beschikbaar';
  }

  @override
  String get settings_language_card_title => 'Vertoontaal';

  @override
  String get settings_privacy_stance_title => 'Op het apparaat standaard';

  @override
  String get settings_privacy_stance_body =>
      'BladeWatch loopt volledig op de hoofdunit. Geen telemetrie verlaat je auto behalve via de tunnels en integraties die je expliciet configureert.';

  @override
  String get settings_privacy_overline_storage => 'LOCALE opslag';

  @override
  String get settings_privacy_overline_reset => 'DATA Reset';

  @override
  String get settings_privacy_storage_clips_label => 'Clips op schijf';

  @override
  String get settings_privacy_storage_size_label => 'Totale grootte';

  @override
  String get settings_privacy_storage_unavailable => 'Niet beschikbaar';

  @override
  String settings_privacy_storage_count_format_plural(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 clips',
      one: '$arg1 clip',
    );
    return '$_temp0';
  }

  @override
  String get settings_privacy_reset_subtitle =>
      'Kies categorieën: opnames, gebeurtenissen, serviceconfigs, gecachte telemetrie...';

  @override
  String get settings_developer_overline => 'ONTWIKKELAAR';

  @override
  String get settings_developer_timing_logs_title => 'Timinglogs service';

  @override
  String get settings_developer_timing_logs_subtitle =>
      'Registreer tijdmarkeringen tijdens het opstarten van de service. Schakel uit bij normaal gebruik om logcat schoon te houden.';

  @override
  String get settings_developer_debug_logs_title => 'Ontwikkelaars-debuglogs';

  @override
  String get settings_developer_debug_logs_subtitle =>
      'Registreer alle Activity- en Fragment-levenscyclusgebeurtenissen en opstartstappen naar /storage/emulated/0/BladeWatch/data/debug_app.log. Crashes worden altijd vastgelegd. Standaard uit.';

  @override
  String diagnostics_camera_value_camera_n(Object arg1) {
    return 'Camera $arg1';
  }

  @override
  String diagnostics_camera_value_camera_n_manual(Object arg1) {
    return 'Camera $arg1 (handmatig)';
  }

  @override
  String get diagnostics_camera_value_probing => 'Onderzoeken…';

  @override
  String get diagnostics_camera_value_offline => 'Offline';

  @override
  String diagnostics_battery_value_soh(Object arg1) {
    return '$arg1%';
  }

  @override
  String get diagnostics_battery_value_pending => 'Gegevens in afwachting';

  @override
  String diagnostics_battery_value_charge(Object arg1) {
    return '$arg1%';
  }

  @override
  String dashboard_recordings_value_live(Object arg1) {
    return '● $arg1';
  }

  @override
  String dashboard_insight_storage_milestone(num arg1, Object arg2) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 clips · $arg2 opgenomen',
      one: '$arg1 clip · $arg2 opgenomen',
    );
    return '$_temp0';
  }

  @override
  String get vehicle_tab_trunk => 'Kofferbak';

  @override
  String get vehicle_tab_climate => 'Klimaat';

  @override
  String get vehicle_tab_windows => 'Ramen';

  @override
  String get vehicle_tab_lights => 'Verlichting';

  @override
  String get vehicle_tab_adas => 'ADAS';

  @override
  String get vehicle_control_charging_tab => 'Opladen';

  @override
  String get vehicle_locked => 'Op slot';

  @override
  String get vehicle_unlocked => 'Geopend';

  @override
  String get vehicle_range_label => 'Bereik';

  @override
  String get vehicle_data_unavailable => 'Voertuiggegevens niet beschikbaar.';

  @override
  String get vehicle_action_failed =>
      'Actie mislukt. Controleer de voertuigverbinding.';

  @override
  String get vehicle_open_trunk => 'Kofferbak openen';

  @override
  String get vehicle_close_trunk => 'Kofferbak sluiten';

  @override
  String get vehicle_trunk_info_open =>
      'Bij het openen van de kofferbak wordt de auto eerst ontgrendeld.';

  @override
  String get vehicle_ac_on => 'AC Aan';

  @override
  String get vehicle_ac_off => 'AC uitgeschakeld';

  @override
  String get vehicle_max_cooling_on => 'Max. koeling: AAN';

  @override
  String get vehicle_max_cooling_off => 'Max. koeling: UIT';

  @override
  String get vehicle_screen_on => 'Scherm: AAN';

  @override
  String get vehicle_screen_off => 'Scherm: UIT';

  @override
  String get vehicle_media_volume_label => 'Mediavolume';

  @override
  String get vehicle_media_mute => 'Dempen';

  @override
  String get vehicle_media_muted => 'Gedempt';

  @override
  String get vehicle_front_defrost => 'Voorruitverwarming';

  @override
  String get vehicle_rear_defrost => 'Achterruitverwarming';

  @override
  String get vehicle_temp_label => 'Temperatuur';

  @override
  String get vehicle_fan_speed_label => 'Ventilatorsnelheid';

  @override
  String vehicle_fan_level(Object arg1) {
    return 'Stand $arg1';
  }

  @override
  String vehicle_outside_temp_fmt(Object arg1) {
    return 'Buiten: $arg1°C';
  }

  @override
  String get vehicle_all_windows => 'Alle ramen';

  @override
  String get vehicle_window_awake_note =>
      'Werkt alleen wanneer de auto wakker is.';

  @override
  String get vehicle_window_front_left => 'Linksvoor';

  @override
  String get vehicle_window_front_right => 'Rechtsvoor';

  @override
  String get vehicle_window_rear_left => 'Linksachter';

  @override
  String get vehicle_window_rear_right => 'Rechtsachter';

  @override
  String get vehicle_window_close => 'Sluiten';

  @override
  String get vehicle_window_close_vent => 'Kier sluiten';

  @override
  String get vehicle_window_vent_12 => 'Kier 12%';

  @override
  String get vehicle_window_open_all => 'Alles openen';

  @override
  String get vehicle_sunroof => 'Zonnedak';

  @override
  String get vehicle_sunshade => 'Zonnescherm';

  @override
  String get vehicle_btn_drl_title => 'Daglicht';

  @override
  String get vehicle_btn_slw_title => 'Waarschuwing voor snelheidslimiet';

  @override
  String get vehicle_control_section_charge_cap => 'Laadlimiet';

  @override
  String get vehicle_charge_cap_not_supported =>
      'Laadlimiet wordt niet ondersteund door dit voertuig.';

  @override
  String get vehicle_charge_limit_label => 'Laadlimiet';

  @override
  String get vehicle_enable_charge_limit => 'Laadlimiet inschakelen';

  @override
  String get vehicle_charge_limit_range => 'Minimaal 50%, maximaal 100%';

  @override
  String get vehicle_tyre_no_signal => 'GEEN SIGNAAL';

  @override
  String get vehicle_tyre_slow_leak => 'TRAAG LEK';

  @override
  String get vehicle_tyre_fast_leak => 'SNEL LEK';

  @override
  String get vehicle_tyre_low => 'LAAG';

  @override
  String get vehicle_tyre_high => 'HOOG';

  @override
  String get vehicle_tyre_ok => 'OK';

  @override
  String get vehicle_tyre_check_pressure => 'Bandenspanning controleren';

  @override
  String get vehicle_toggle_on => 'AAN';

  @override
  String get vehicle_toggle_off => 'UIT';

  @override
  String get vehicle_err_climate_control => 'Klimaatregeling mislukt.';

  @override
  String get vehicle_err_max_cooling => 'Max. koeling mislukt.';

  @override
  String get vehicle_err_drl_control => 'Bediening dagrijverlichting mislukt.';

  @override
  String get vehicle_err_slw_control => 'ADAS-bediening mislukt.';

  @override
  String get vehicle_err_charge_limit_toggle => 'Laadlimiet schakelen mislukt.';

  @override
  String vehicle_a11y_decrease_fmt(Object arg1) {
    return '$arg1 verlagen';
  }

  @override
  String vehicle_a11y_increase_fmt(Object arg1) {
    return '$arg1 verhogen';
  }

  @override
  String get vehicle_stale_connecting => 'Verbinden…';

  @override
  String get vehicle_appearance_model_title => 'Model selecteren';

  @override
  String get vehicle_appearance_custom_color => 'Eigen kleur';

  @override
  String vehicle_status_charge_fmt(Object arg1) {
    return 'Lading: $arg1%';
  }

  @override
  String vehicle_status_range_fmt(Object arg1) {
    return 'Bereik: $arg1 km';
  }

  @override
  String vehicle_status_fuel_fmt(Object arg1) {
    return 'Brandstof: $arg1%';
  }

  @override
  String vehicle_status_fuel_range_fmt(Object arg1) {
    return 'Brandstofbereik: $arg1 km';
  }

  @override
  String get vehicle_status_charge_unknown => 'Lading: —';

  @override
  String get vehicle_status_range_unknown => 'Bereik: —';

  @override
  String get startup_subtitle => 'Je dashcam wordt klaargemaakt';

  @override
  String get startup_header_preparing => 'Alles wordt klaargemaakt…';

  @override
  String get startup_header_starting => 'Opstarten…';

  @override
  String get startup_header_verifying => 'Bijna klaar…';

  @override
  String get startup_header_ready => 'Alles is klaar';

  @override
  String get startup_daemon_camera => 'Camera';

  @override
  String get startup_daemon_camera_desc => 'Live beeld & opname';

  @override
  String get startup_daemon_sentry => 'Bewakingsmodus';

  @override
  String get startup_daemon_sentry_desc => 'Bewegingsdetectie & waarschuwingen';

  @override
  String get startup_daemon_parking => 'Parkeerbewaking';

  @override
  String get startup_daemon_parking_desc =>
      'Houdt de wacht tijdens het parkeren';

  @override
  String get startup_status_waiting => 'Wachten';

  @override
  String get startup_status_starting => 'Starten';

  @override
  String get startup_status_ready => 'Gereed';

  @override
  String get startup_status_failed => 'Mislukt';

  @override
  String get startup_continue_anyway => 'Toch doorgaan';

  @override
  String get startup_continue => 'Doorgaan →';

  @override
  String get live_retry => 'Opnieuw';

  @override
  String get live_connecting => 'Verbinden met camera…';

  @override
  String live_error_fmt(Object arg1) {
    return 'Fout: $arg1';
  }

  @override
  String live_camera_unavailable_fmt(Object arg1) {
    return 'Camera niet beschikbaar\n$arg1';
  }

  @override
  String get live_direction_all => 'Alle';

  @override
  String get live_direction_front => 'Voor';

  @override
  String get live_direction_right => 'Rechts';

  @override
  String get live_direction_rear => 'Achter';

  @override
  String get live_direction_left => 'Links';

  @override
  String get trip_no_route_data => 'Geen routegegevens voor deze rit';

  @override
  String get trips_tab_trips => 'Ritten';

  @override
  String get trips_tab_stats => 'Statistieken';

  @override
  String get trips_tab_storage => 'Opslag';

  @override
  String get trips_filter_7_days => '7 dagen';

  @override
  String get trips_filter_14_days => '14 dagen';

  @override
  String get trips_filter_30_days => '30 dagen';

  @override
  String trips_load_error(Object message) {
    return 'Fout: $message';
  }

  @override
  String get trips_empty_state => 'Nog geen ritten geregistreerd';

  @override
  String get trips_period_summary_title => 'Periodeoverzicht';

  @override
  String get trips_stat_trips => 'Ritten';

  @override
  String get trips_stat_hours => 'Uren';

  @override
  String get trips_stat_efficiency => 'Efficiëntie';

  @override
  String get trips_stat_kwh => 'kWh';

  @override
  String get trips_stat_kwh_per_100km => 'kWh/100km';

  @override
  String trips_score_label(Object score) {
    return 'Score: $score';
  }

  @override
  String get trips_driver_score_title => 'Rijderscore';

  @override
  String trips_driver_score_overall(Object score) {
    return 'Totaal: $score / 100';
  }

  @override
  String get trips_range_title => 'Persoonlijke actieradius';

  @override
  String trips_range_byd_estimate(Object km) {
    return 'BYD-schatting: $km';
  }

  @override
  String trips_range_fuel(Object km) {
    return 'Brandstofbereik: $km';
  }

  @override
  String get trips_range_no_data => 'Nog niet genoeg gegevens';

  @override
  String get trips_dna_title => 'Rij-DNA';

  @override
  String get trips_dna_anticipation => 'Anticipatie';

  @override
  String get trips_dna_smoothness => 'Vloeiendheid';

  @override
  String get trips_dna_speed_discipline => 'Snelheidsdiscipline';

  @override
  String get trips_dna_efficiency => 'Efficiëntie';

  @override
  String get trips_dna_consistency => 'Consistentie';

  @override
  String get trips_storage_title => 'Ritopslag';

  @override
  String get trips_storage_analytics_label => 'Ritanalyse';

  @override
  String get trips_storage_rate_label => 'Elektriciteitstarief';

  @override
  String get trips_storage_fuel_price_label => 'Brandstofprijs (per liter)';

  @override
  String get trips_storage_tank_capacity_label => 'Tankinhoud (liter)';

  @override
  String get trips_storage_distance_unit_label => 'Afstandseenheid';

  @override
  String get trips_storage_efficiency_unit_label => 'Eenheid stroomverbruik';

  @override
  String get trips_storage_fuel_efficiency_unit_label =>
      'Eenheid brandstofverbruik';

  @override
  String get trips_storage_location_label => 'Opslaglocatie';

  @override
  String get trips_storage_internal => 'Intern';

  @override
  String get trips_storage_sd_card => 'SD-kaart';

  @override
  String get trips_storage_sd_card_unavailable => 'SD-kaart (n.v.t.)';

  @override
  String get trips_storage_apply => 'Wijzigingen toepassen';

  @override
  String trips_storage_usage_line(
    Object used,
    Object unit,
    Object limit,
    Object count,
  ) {
    return '$used $unit gebruikt / limiet $limit MB · $count ritten';
  }

  @override
  String get trips_sync_title => 'Databasecatalogus';

  @override
  String get trips_sync_description =>
      'Stemt de ritindex af op de telemetriebestanden op schijf.';

  @override
  String get trips_sync_button => 'Database synchroniseren';

  @override
  String get trips_sync_running => 'Bezig met synchroniseren…';

  @override
  String trips_sync_success(Object added, Object removed, Object total) {
    return 'Synchronisatie gelukt: +$added -$removed ($total totaal)';
  }

  @override
  String get trips_sync_failed_generic => 'Synchronisatie mislukt';

  @override
  String get trips_detail_summary_title => 'Ritoverzicht';

  @override
  String get trips_detail_distance => 'Afstand';

  @override
  String get trips_detail_duration => 'Duur';

  @override
  String get trips_detail_energy => 'Energie';

  @override
  String get trips_detail_avg_speed => 'Gem. snelheid';

  @override
  String get trips_detail_max_speed => 'Max. snelheid';

  @override
  String get trips_detail_soc => 'Laadniveau';

  @override
  String get trips_detail_cost => 'Kosten';

  @override
  String get trips_detail_ext_temp => 'Buitentemp.';

  @override
  String get trips_detail_fuel_used => 'Brandstof';

  @override
  String get trips_detail_fuel_cost => 'Brandstofkosten';

  @override
  String get trips_detail_electric_cost => 'Stroomkosten';

  @override
  String get trips_detail_elev_gain => 'Hoogtewinst';

  @override
  String get trips_detail_scores_title => 'Rijscores';

  @override
  String get trips_detail_unavailable => 'Ritgegevens niet beschikbaar';

  @override
  String get trips_detail_loading => 'Rit laden…';

  @override
  String trips_detail_route_points(Object count) {
    return '$count GPS-punten vastgelegd';
  }

  @override
  String get rec_severity_critical => 'KRITIEK';

  @override
  String get rec_severity_alert => 'ALARM';

  @override
  String get location_loading_title => 'Kaart laden';

  @override
  String get location_permission_missing_title => 'Locatietoestemming vereist';

  @override
  String get location_permission_denied_title => 'Toestemming geweigerd';

  @override
  String get location_provider_disabled_title => 'GPS uitgeschakeld';

  @override
  String get location_waiting_for_fix_title => 'Wachten op GPS-signaal';

  @override
  String get location_car_location_title => 'Locatie voertuig';

  @override
  String get location_stale_title => 'Locatie verouderd';

  @override
  String get location_tile_failure_title => 'Kaart niet beschikbaar';

  @override
  String get location_tile_failure_subtitle => 'Netwerk niet beschikbaar';

  @override
  String get location_error_title => 'Locatiefout';

  @override
  String get location_action_grant => 'Toestaan';

  @override
  String get location_action_retry => 'Opnieuw proberen';

  @override
  String get location_mode_auto => 'Automatisch';

  @override
  String get location_mode_light => 'Licht';

  @override
  String get location_mode_dark => 'Donker';

  @override
  String get cd_recenter_on_car => 'Centreren op voertuig';

  @override
  String get recording_lib_no_recordings_normal => 'Geen normale opnames';

  @override
  String get recording_lib_no_recordings_sentry =>
      'Geen bewakingsgebeurtenissen';

  @override
  String get recording_lib_no_recordings_proximity =>
      'Geen nabijheidsgebeurtenissen';

  @override
  String recording_lib_camera_badge(Object arg1) {
    return 'C$arg1';
  }

  @override
  String get video_player_legend_person => 'persoon';

  @override
  String get video_player_legend_car => 'auto';

  @override
  String get video_player_legend_bike => 'fiets';

  @override
  String get video_player_legend_motion => 'beweging';

  @override
  String get recording_lib_proximity_very_close => 'zeer dichtbij';

  @override
  String get recording_lib_proximity_close => 'dichtbij';

  @override
  String get recording_lib_proximity_mid => 'gemiddeld';

  @override
  String get recording_lib_proximity_far => 'ver';

  @override
  String get surveillance_tab_general => 'Algemeen';

  @override
  String get surveillance_tab_detection => 'Detectie';

  @override
  String get surveillance_tab_recording => 'Opname';

  @override
  String get surveillance_tab_storage => 'Opslag';

  @override
  String get surveillance_tab_advanced => 'Geavanceerd';

  @override
  String get surveillance_general_title => 'Bewakingsmodus';

  @override
  String get surveillance_general_enable => 'Bewaking inschakelen';

  @override
  String get surveillance_general_status => 'Status';

  @override
  String get surveillance_general_status_running => 'Actief';

  @override
  String get surveillance_general_status_idle => 'Inactief';

  @override
  String get surveillance_general_events_today => 'Gebeurtenissen vandaag';

  @override
  String get surveillance_safe_locations_title => 'Veilige locaties';

  @override
  String get surveillance_safe_locations_subtitle =>
      'Camera start hier niet bij parkeren';

  @override
  String get surveillance_safe_locations_enable =>
      'Uitschakelen bij veilige locaties';

  @override
  String get surveillance_safe_locations_empty =>
      'Nog geen veilige locaties toegevoegd';

  @override
  String get surveillance_safe_locations_add_current =>
      'Huidige locatie toevoegen als veilige zone';

  @override
  String get surveillance_safe_locations_no_gps =>
      'Gps-locatie niet beschikbaar';

  @override
  String surveillance_safe_locations_zone_label(Object arg1, Object arg2) {
    return '$arg1  (${arg2}m)';
  }

  @override
  String get surveillance_detection_title => 'Detectie-instellingen';

  @override
  String get surveillance_detection_preset_label => 'Omgevingsvoorinstelling';

  @override
  String get surveillance_preset_outdoor => 'Buiten';

  @override
  String get surveillance_preset_garage => 'Garage';

  @override
  String get surveillance_preset_street => 'Straat';

  @override
  String get surveillance_preset_custom => 'Aangepast';

  @override
  String surveillance_detection_sensitivity_label(Object arg1) {
    return 'Gevoeligheid (1=streng, 5=gevoelig): $arg1';
  }

  @override
  String get surveillance_detection_objects_label => 'Objecten detecteren';

  @override
  String get surveillance_detection_object_person => 'persoon';

  @override
  String get surveillance_detection_object_car => 'auto';

  @override
  String get surveillance_detection_object_bike => 'fiets';

  @override
  String get surveillance_recording_title => 'Gebeurtenisopname';

  @override
  String surveillance_recording_pre_label(Object arg1) {
    return 'Vooropname (seconden vóór gebeurtenis): $arg1';
  }

  @override
  String surveillance_recording_post_label(Object arg1) {
    return 'Naopname (seconden na gebeurtenis): $arg1';
  }

  @override
  String surveillance_seconds_value(Object arg1) {
    return '${arg1}s';
  }

  @override
  String get surveillance_storage_title => 'Bewakingsopslag';

  @override
  String get surveillance_storage_location_label => 'Opslaglocatie';

  @override
  String get surveillance_storage_internal => 'Intern';

  @override
  String get surveillance_storage_sd_card => 'SD-kaart';

  @override
  String get surveillance_storage_sd_card_na => 'SD-kaart (n.v.t.)';

  @override
  String get surveillance_storage_limit_label =>
      'Opslaglimiet — verwijdert automatisch de oudste bij bereiken';

  @override
  String get surveillance_storage_usage_label => 'Opslaggebruik';

  @override
  String get surveillance_storage_files_label => 'Bestanden';

  @override
  String surveillance_storage_usage(Object arg1, Object arg2) {
    return '$arg1 gebruikt / limiet $arg2';
  }

  @override
  String surveillance_storage_files(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 gebeurtenissen',
      one: '$arg1 gebeurtenis',
    );
    return '$_temp0';
  }

  @override
  String get surveillance_storage_path_label => 'Pad';

  @override
  String get surveillance_format_title => 'Externe schijf formatteren';

  @override
  String get surveillance_format_warning =>
      'Verwijdert permanent ALLE gegevens op de sd-kaart of usb-stick.';

  @override
  String get surveillance_format_button => 'SD-kaart/USB formatteren';

  @override
  String get surveillance_format_confirm =>
      'Tik nogmaals — ALLE gegevens worden GEWIST';

  @override
  String get surveillance_format_running => 'Formatteren… even geduld';

  @override
  String get surveillance_dismiss => 'Sluiten';

  @override
  String get surveillance_sync_title => 'Databasecatalogus';

  @override
  String get surveillance_sync_description =>
      'Synchroniseert de bewakingsindex met bestanden op de schijf.';

  @override
  String get surveillance_sync_button => 'Database synchroniseren';

  @override
  String get surveillance_sync_running => 'Synchroniseren…';

  @override
  String get surveillance_advanced_camera_title => 'Camerakeuze';

  @override
  String get surveillance_advanced_camera_front => 'Voor';

  @override
  String get surveillance_advanced_camera_right => 'Rechts';

  @override
  String get surveillance_advanced_camera_rear => 'Achter';

  @override
  String get surveillance_advanced_camera_left => 'Links';

  @override
  String get surveillance_advanced_ai_title => 'AI en afschrikking';

  @override
  String get surveillance_advanced_ai_detection => 'AI-detectie';

  @override
  String get surveillance_advanced_night_mode => 'Nachtmodus';

  @override
  String get surveillance_advanced_deterrent_label => 'Afschrikkingsactie';

  @override
  String get surveillance_deterrent_silent => 'Stil';

  @override
  String get surveillance_deterrent_horn => 'Claxon';

  @override
  String get surveillance_deterrent_flash => 'Flits';

  @override
  String get surveillance_apply_button => 'Wijzigingen toepassen';

  @override
  String get surveillance_apply_failed => 'Opslaan mislukt';

  @override
  String get surveillance_general_battery_warning =>
      'Bewakingsmodus gebruikt extra stroom uit de 12V-accu zolang deze actief is.';

  @override
  String get surveillance_general_camera_contention_warning =>
      'Een andere app gebruikt op dit moment de camera.';

  @override
  String get pairing_title => 'Apparaat koppelen';

  @override
  String get pairing_scan_hint =>
      'Scan met de BladeWatch-app op je telefoon. De code werkt maar één keer.';

  @override
  String pairing_expires_in(String time) {
    return 'Verloopt over $time';
  }

  @override
  String get pairing_expired => 'Deze code is verlopen.';

  @override
  String get pairing_new_code => 'Nieuwe code';

  @override
  String get pairing_remote_note =>
      'Koppelen zet externe toegang voor deze auto aan.';

  @override
  String get pairing_lan_title => 'Directe verbinding via deze wifi';

  @override
  String get pairing_lan_body =>
      'Een gekoppeld apparaat op dezelfde wifi als de auto maakt rechtstreeks en versleuteld verbinding, zonder via internet. Uit tot je het aanzet.';

  @override
  String get pairing_devices_title => 'Gekoppelde apparaten';

  @override
  String get pairing_devices_empty => 'Nog geen apparaten gekoppeld.';

  @override
  String get pairing_remove => 'Verwijderen';

  @override
  String pairing_remove_confirm_title(String name) {
    return '$name verwijderen?';
  }

  @override
  String get pairing_remove_confirm_body =>
      'Het verliest direct de toegang. Je andere apparaten blijven werken.';

  @override
  String get pairing_error =>
      'De cameraservice reageerde niet. Probeer het opnieuw.';

  @override
  String get pairing_wifi_hint =>
      'Tv of computer? Kies ‘Koppelen via wifi’ in de BladeWatch-app daarop. Directe verbinding moet aan staan.';

  @override
  String pairing_wifi_title(String name) {
    return '$name koppelen?';
  }

  @override
  String get pairing_wifi_body =>
      'Koppel alleen als daar hetzelfde getal staat.';

  @override
  String get pairing_wifi_accept => 'Koppelen';

  @override
  String get pairing_wifi_refuse => 'Niet koppelen';

  @override
  String get daemon_name_pear => 'Toegang op afstand (Pear)';

  @override
  String get pear_status_reachable => 'Overal bereikbaar';

  @override
  String get pear_status_unreachable =>
      'Niet bereikbaar: geen verbinding met het Pear-netwerk';

  @override
  String get pear_status_unknown => 'Bereikbaarheid onbekend';

  @override
  String pear_devices_connected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apparaten verbonden',
      one: '$count apparaat verbonden',
      zero: 'Geen apparaten verbonden',
    );
    return '$_temp0';
  }

  @override
  String pear_last_connection(String time) {
    return 'Laatste verbinding: $time';
  }

  @override
  String get pear_tile_off => 'Uit';

  @override
  String get trips_cost_total => 'Totale kosten';

  @override
  String get trips_cost_no_rate =>
      'Stel een elektriciteitstarief in bij de ritinstellingen om kosten te zien.';

  @override
  String get trips_cost_mixed_currency =>
      'Ritten zijn in meer dan één valuta berekend, dus er wordt geen totaal getoond.';

  @override
  String dashboard_chip_gear(String gear) {
    return 'Versnelling $gear';
  }

  @override
  String dashboard_chip_drive_mode(String mode) {
    return 'Modus: $mode';
  }

  @override
  String dashboard_chip_auto_hold(String state) {
    return 'Auto Hold: $state';
  }

  @override
  String get auto_hold_disabled => 'Uit';

  @override
  String get auto_hold_enabled => 'Aan';

  @override
  String get auto_hold_active => 'Houdt vast';

  @override
  String get dashboard_hud_overview => 'Overzicht';

  @override
  String get dashboard_hud_telemetry => 'Telemetrie';

  @override
  String get dashboard_hud_link_active => 'SECURE_LINK: ACTIVE';

  @override
  String get dashboard_hud_link_offline => 'SECURE_LINK: OFFLINE';

  @override
  String get settings_section_relay => 'Relaytoegang';

  @override
  String get settings_relay_subtitle =>
      'Bereik de auto via mobiele data terwijl hij online is via zijn simkaart.';

  @override
  String get settings_relay_use_title => 'Mijn relay gebruiken';

  @override
  String get settings_relay_use_subtitle =>
      'Alleen voor een relay die je zelf beheert, met dezelfde sleutel van 12 cijfers op de relay en op elke telefoon.';

  @override
  String get settings_relay_key_label => 'Relaysleutel';

  @override
  String get settings_relay_key_invalid =>
      'Voer de relaysleutel van 12 cijfers in.';

  @override
  String get settings_relay_key_needed =>
      'Voer je relaysleutel in om de relay te gaan gebruiken.';

  @override
  String get settings_relay_save => 'Opslaan';

  @override
  String get settings_relay_change => 'Wijzigen';

  @override
  String get settings_relay_remove => 'Sleutel verwijderen';

  @override
  String get settings_relay_save_failed =>
      'Opslaan mislukt. Probeer het opnieuw.';

  @override
  String get settings_relay_explainer =>
      'Je telefoon en de auto maken waar mogelijk rechtstreeks verbinding. De relay wordt alleen gebruikt als beide op mobiele netwerken zitten die dat blokkeren, en hij kan niet lezen wat hij doorstuurt.';

  @override
  String get settings_section_security => 'Beveiliging';

  @override
  String get settings_section_security_subtitle =>
      'Vereis een pincode om Instellingen en Bewaking te openen.';

  @override
  String get settings_lock_switch_label => 'Instellingen-pincode';

  @override
  String get settings_lock_change_pin => 'Pincode wijzigen';

  @override
  String get settings_lock_enter_title => 'Pincode invoeren';

  @override
  String get settings_lock_enter_subtitle =>
      'Voer je 6-cijferige instellingen-pincode in';

  @override
  String get settings_lock_new_pin_title => 'Nieuwe pincode instellen';

  @override
  String get settings_lock_confirm_pin_title => 'Bevestig je nieuwe pincode';

  @override
  String get settings_lock_mismatch =>
      'Pincodes komen niet overeen. Probeer het opnieuw.';

  @override
  String settings_lock_wrong_pin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Onjuiste pincode. Nog $count pogingen over.',
      one: 'Onjuiste pincode. Nog $count poging over.',
    );
    return '$_temp0';
  }

  @override
  String settings_lock_locked_out(String time) {
    return 'Te veel pogingen. Probeer het over $time opnieuw.';
  }

  @override
  String get settings_lock_unreachable =>
      'Kan de BladeWatch-service momenteel niet bereiken.';

  @override
  String get settings_lock_disable_confirm_title =>
      'Instellingen-pincode uitschakelen?';

  @override
  String get settings_lock_disable_confirm_body =>
      'Instellingen openen zonder pincode totdat je deze weer inschakelt.';

  @override
  String get settings_lock_turn_off => 'Uitschakelen';

  @override
  String get settings_lock_explainer =>
      'Deze pincode wordt gedeeld met elke gekoppelde companion. Een companion met vingerafdruk- of gezichtsherkenning kan hem resetten als je hem vergeet.';

  @override
  String get settings_lock_backspace => 'Laatste cijfer verwijderen';

  @override
  String get settings_lock_save_failed =>
      'Opslaan is mislukt. Probeer het opnieuw.';

  @override
  String get dashboard_trip_start => 'Rit starten';

  @override
  String get dashboard_trip_stop => 'Rit stoppen';

  @override
  String dashboard_trip_manual_running(String elapsed, String distance) {
    return 'Handmatige rit wordt opgenomen · $elapsed · $distance';
  }

  @override
  String get dashboard_trip_auto_running_hint =>
      'Automatische rit bezig. Een handmatige rit starten beëindigt die en begint een nieuwe.';

  @override
  String get dashboard_trip_error =>
      'Kan de auto niet bereiken. Probeer het opnieuw.';

  @override
  String get trip_reminder_title => 'Rit wordt nog opgenomen';

  @override
  String trip_reminder_body_acc_off(String elapsed) {
    return 'Je hebt de auto uitgezet terwijl je handmatige rit werd opgenomen ($elapsed tot nu toe).';
  }

  @override
  String trip_reminder_body_parked(String elapsed) {
    return 'De auto staat al 30 minuten geparkeerd terwijl je handmatige rit werd opgenomen ($elapsed tot nu toe).';
  }

  @override
  String get trip_reminder_keep => 'Blijven opnemen';

  @override
  String get trip_reminder_stop => 'Rit stoppen';

  @override
  String get trips_manual_badge => 'Handmatig';

  @override
  String get trips_detail_ev_title => 'Elektrisch rijden (EV)';

  @override
  String get trips_detail_hev_title => 'Hybride rijden (HEV)';

  @override
  String get trips_detail_kwh_per_100km => 'kWh / 100 km';

  @override
  String get trips_detail_kwh_per_100mi => 'kWh / 100 mi';

  @override
  String get trips_detail_l_per_100km => 'l / 100 km';

  @override
  String get trips_detail_l_per_100mi => 'l / 100 mi';

  @override
  String dashboard_trip_live_cost(String electric, String fuel, String total) {
    return 'Tot nu toe: elektriciteit $electric · brandstof $fuel · totaal $total';
  }

  @override
  String dashboard_trip_live_cost_ev(String electric) {
    return 'Tot nu toe: elektriciteit $electric';
  }

  @override
  String get settings_section_share => 'Rit delen';

  @override
  String get settings_share_subtitle =>
      'Deel de live locatie van een rit via je eigen server';

  @override
  String get share_intro =>
      'Koppel de auto aan je eigen BladeWatch-deelserver. Tijdens een handmatige rit geeft \"Locatie delen\" op het dashboard dan een link naar de live positie en de route sinds de start.';

  @override
  String get share_server_url => 'Serveradres';

  @override
  String get share_code => 'Koppelcode';

  @override
  String get share_pair => 'Koppelen';

  @override
  String share_paired_to(String url) {
    return 'Gekoppeld met $url';
  }

  @override
  String get share_unpair => 'Ontkoppelen';

  @override
  String share_unpair_confirm(String url) {
    return 'De auto ontkoppelen van $url? Een lopende deling stopt.';
  }

  @override
  String get share_err_invalid_code =>
      'De code is onjuist, al gebruikt of verlopen: maak een nieuwe op de beheerpagina.';

  @override
  String get share_err_insecure_url => 'Het adres moet beginnen met https://';

  @override
  String get share_err_bad_url =>
      'Vul alleen het serveradres in, zoals https://share.example.com';

  @override
  String get share_err_unreachable => 'De server is niet bereikbaar.';

  @override
  String get share_err_server => 'De server weigerde het verzoek.';

  @override
  String get share_err_unauthorized =>
      'De server accepteert deze auto niet meer: koppel hem opnieuw.';

  @override
  String get share_err_not_paired =>
      'Koppel de auto eerst met je deelserver: Instellingen > Rit delen.';

  @override
  String get share_err_no_trip => 'Start eerst een rit.';

  @override
  String get dashboard_share_location => 'Locatie delen';

  @override
  String get dashboard_sharing_location => 'Locatie wordt gedeeld: link tonen';

  @override
  String get share_dialog_title => 'Link naar live locatie';

  @override
  String get share_dialog_privacy =>
      'Iedereen met deze link ziet de live positie van de auto tot je stopt met delen of de rit beëindigt.';

  @override
  String get share_stop => 'Stoppen met delen';

  @override
  String get share_copy => 'Link kopiëren';

  @override
  String get share_copied => 'Link gekopieerd';

  @override
  String get share_sync_now => 'Nu synchroniseren';

  @override
  String get share_synced => 'Locatiegegevens verzonden';

  @override
  String get trips_delete_tooltip => 'Rit verwijderen';

  @override
  String get trips_delete_confirm =>
      'Deze rit verwijderen? De route en statistieken worden van de auto gewist. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get trips_delete_failed => 'Kan de rit niet verwijderen';
}
