// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get app_name => 'BladeWatch';

  @override
  String get accessibility_service_description =>
      'Garde la surveillance du véhicule sur le fond active. Ce service ne lit ni n\'interagit avec le contenu de l\'écran.';

  @override
  String get action_cancel => 'Annuler';

  @override
  String get action_clear_plain => 'Effacer';

  @override
  String get action_select_all => 'Sélectionnez tous';

  @override
  String get action_select_all_short => 'Tout';

  @override
  String get action_select => 'Sélectionner';

  @override
  String get action_deselect_all => 'Tout désélectionner';

  @override
  String get action_delete => 'Supprimer';

  @override
  String get action_done => 'TERMINÉ';

  @override
  String get action_remind_me_later => 'RAPPELER PLUS TARD';

  @override
  String get action_retry => 'Réessayer';

  @override
  String get action_run => 'Exécuter';

  @override
  String get action_clear_output => 'Effacer la sortie';

  @override
  String get cd_camera => 'Caméra';

  @override
  String get cd_qr => 'QR';

  @override
  String get cd_qr_code => 'Code QR';

  @override
  String get cd_clear_logs => 'Effacer les journaux';

  @override
  String get cd_expand_collapse => 'Développer/Réduire';

  @override
  String get cd_recording_status => 'Statut de l\'enregistrement';

  @override
  String get cd_trip_tracking_status => 'Statut du suivi du voyage';

  @override
  String get cd_video_thumbnail => 'Miniature vidéo';

  @override
  String get cd_play => 'Lire';

  @override
  String get cd_back => 'Retour';

  @override
  String get cd_play_pause => 'Lecture/Pause';

  @override
  String get cd_player_prev => 'Enregistrement précédent';

  @override
  String get cd_player_next => 'Enregistrement suivant';

  @override
  String get cd_player_maximize => 'Agrandir le lecteur';

  @override
  String get cd_player_minimize => 'Quitter le plein écran';

  @override
  String get cd_delete => 'Supprimer';

  @override
  String get cd_decrease => 'Diminuer';

  @override
  String get cd_increase => 'Augmenter';

  @override
  String get cd_expand => 'Développer';

  @override
  String get cd_configure => 'Configurer';

  @override
  String get cd_download_log => 'Télécharger le journal';

  @override
  String get cd_reset => 'Réinitialiser';

  @override
  String get cd_battery => 'Batterie';

  @override
  String get cd_step_completed => 'Étape terminée';

  @override
  String get cd_permission_granted => 'Autorisation accordée';

  @override
  String get overlay_rec_inactive_label => 'REC';

  @override
  String get overlay_trip_inactive_label => 'Retour';

  @override
  String get daemon_card_subprocesses => 'PROCESSUS';

  @override
  String get logs_panel_title => 'Les journaux';

  @override
  String get url_connecting => 'Connexion…';

  @override
  String get camera_selection_title => 'Sélection de caméra';

  @override
  String get camera_selection_subtitle =>
      'Sélectionnez la source de la caméra panoramique';

  @override
  String get camera_current_auto => 'Actuel: Auto';

  @override
  String get camera_option_auto =>
      'Détection automatique (détection au démarrage)';

  @override
  String get camera_option_0 => 'Caméra 0 — Atto décorations';

  @override
  String get camera_option_1 => 'Caméra 1 — Seal (par défaut)';

  @override
  String get camera_option_2 => 'Caméra 2';

  @override
  String get camera_option_3 => 'Caméra 3';

  @override
  String get camera_option_4 => 'Caméra 4';

  @override
  String get camera_option_5 => 'Caméra 5';

  @override
  String get camera_selection_hint =>
      'Auto sélectionne la bonne caméra pour votre finition à chaque démarrage. Caméra 1 = BYD Seal, Caméra 0 = finitions Atto. Redémarrez le service caméra après avoir changé l\'identifiant de caméra pour que le réglage entre en vigueur.';

  @override
  String get dashboard_qr_waiting => 'En attendant le tunnel...';

  @override
  String get dashboard_daemons_running_default => '0/5 en cours';

  @override
  String get dashboard_regenerate_token => 'Régénérer le jeton';

  @override
  String get cd_set_password => 'Définir un mot de passe personnalisé';

  @override
  String get toast_password_save_failed =>
      'Échec de l\'enregistrement du mot de passe — service non prêt';

  @override
  String get setup_guide_title => 'Le début';

  @override
  String get setup_guide_subtitle =>
      'Trois étapes rapides pour obtenir la meilleure expérience:';

  @override
  String get setup_step_one_label => '1';

  @override
  String get setup_step_two_label => '2';

  @override
  String get setup_step_three_label => '3';

  @override
  String get setup_language_title => 'Choisissez votre langue';

  @override
  String get setup_language_body =>
      'Par défaut dans la langue de votre unité principale. Appuyez pour choisir une autre pour l\'application BladeWatch et le tunnel Web.';

  @override
  String get setup_language_button => 'Choisissez une langue';

  @override
  String get setup_autostart_title =>
      'Désactiver la restriction de démarrage automatique';

  @override
  String get setup_autostart_body =>
      'Appuyez ci-dessous pour ouvrir BYD Auto-Start, puis décochez BladeWatch ET Service BladeWatch. Sans cela, l’enregistrement ne démarre pas à la mise en route du véhicule — vous devrez ouvrir l’application à chaque fois. BYD réinitialise ce réglage à chaque installation.';

  @override
  String get setup_autostart_button => 'Ouvrez le démarrage automatique BYD';

  @override
  String get setup_overlay_title =>
      'Permettez l\'affichage sur d\'autres applications';

  @override
  String get setup_overlay_body =>
      'Activez cela pour afficher un indicateur d\'état flottant pour l\'enregistrement et le suivi des déplacements en haut d\'autres applications.';

  @override
  String get setup_overlay_button => 'Ouvrez les paramètres de superposition';

  @override
  String get cd_close => 'Fermer';

  @override
  String get language_picker_title => 'La langue';

  @override
  String language_picker_subtitle_fmt(Object arg1) {
    return '$arg1 langues disponibles';
  }

  @override
  String get language_picker_subtitle_pending => 'Choisissez une langue';

  @override
  String get language_auto_title => 'Automobile';

  @override
  String language_auto_subtitle(Object arg1) {
    return 'Système de suivi · $arg1';
  }

  @override
  String get language_not_saved =>
      'Langue appliquée, mais impossible de l’enregistrer : elle sera réinitialisée au redémarrage.';

  @override
  String language_label_auto_fmt(Object arg1) {
    return '$arg1 · Automatique';
  }

  @override
  String get adb_prompt => '\$';

  @override
  String get adb_command_hint => 'Saisissez une commande…';

  @override
  String get adb_preset_commands_header => 'Commandes prédéfinies';

  @override
  String get adb_output_header => 'Résultats';

  @override
  String get adb_output_ready => 'Prêt pour les commandes...';

  @override
  String get adb_console_hero_title => 'Console ADB';

  @override
  String get adb_console_hero_subtitle =>
      'Exécuter les commandes de shell sur l\'appareil';

  @override
  String get adb_console_unavailable_title => 'ADB n\'est pas connecté';

  @override
  String get adb_console_unavailable_body =>
      'Sur ce véhicule, l\'option standard « Débogage USB » des Options pour développeurs ne suffit pas à elle seule — le paramètre ADB sans fil (débogage réseau) propre à l\'unité centrale doit aussi être activé, et une mise à jour système peut le réinitialiser. Réactivez l\'ADB sans fil sur l\'unité centrale, ou connectez-vous par USB.';

  @override
  String get adb_console_auth_pending_title => 'En attente d\'approbation';

  @override
  String get adb_console_auth_pending_body =>
      'Vérifiez sur l\'écran de l\'unité centrale la demande « Autoriser le débogage USB ? » et acceptez-la, puis réessayez.';

  @override
  String get performance_connecting => 'Connexion au moniteur de performances…';

  @override
  String get performance_hero_title => 'Performances du système';

  @override
  String get performance_cpu_title => 'CPU';

  @override
  String get performance_cpu_system_usage => 'Utilisation du système';

  @override
  String get performance_cpu_app_usage => 'Utilisation de l’app';

  @override
  String get performance_frequency_label => 'Fréquence';

  @override
  String get performance_temperature_label => 'Température';

  @override
  String get performance_temperature_na => 'N/A';

  @override
  String get performance_memory_title => 'Mémoire';

  @override
  String get performance_usage_label => 'Utilisation';

  @override
  String get performance_memory_total => 'Total';

  @override
  String get performance_memory_used => 'Utilisée';

  @override
  String get performance_memory_app => 'App';

  @override
  String get performance_gpu_title => 'GPU';

  @override
  String get performance_app_process_title => 'Processus de l\'appli';

  @override
  String get performance_threads_label => 'Threads';

  @override
  String get performance_gc_cycles_label => 'Cycles GC';

  @override
  String get performance_open_fds_label => 'FD ouverts';

  @override
  String get performance_refreshing_footer =>
      'Actualisation toutes les 3 secondes';

  @override
  String get webview_loading => 'La charge...';

  @override
  String get reset_title => 'Réinitialiser les données';

  @override
  String get reset_subtitle => 'Effacer les données accumulées par catégorie';

  @override
  String get reset_warning =>
      'Cette action est irréversible. Les enregistrements, les trajets et l’historique de la batterie seront définitivement supprimés.';

  @override
  String get reset_cat_trips => 'Trajets';

  @override
  String get reset_cat_trips_desc =>
      'L\'historique des voyages, les itinéraires, les visites hebdomadaires ou mensuelles';

  @override
  String get reset_cat_soc_history => 'L\'historique de SoC & 12V';

  @override
  String get reset_cat_soc_history_desc =>
      'échantillons de SoC, sessions de charge, journaux de tension';

  @override
  String get reset_cat_recordings => 'Enregistrements (vidéos)';

  @override
  String get reset_cat_recordings_desc =>
      'Tous les MP4 dans le dossier d\'enregistrements';

  @override
  String get reset_cat_sentry_events => 'Événements de surveillance';

  @override
  String get reset_cat_sentry_events_desc =>
      'Clips d’événements de surveillance et fichiers JSON associés';

  @override
  String get reset_cat_proximity => 'Enregistrements de proximité';

  @override
  String get reset_cat_proximity_desc =>
      'MP4 d\'événements déclenchés par radar';

  @override
  String get reset_cat_trip_files => 'Fichiers de télémétrie de voyage';

  @override
  String get reset_cat_trip_files_desc =>
      'Télémétrie par voyage JSON sur disque';

  @override
  String get recording_lib_chip_any => 'Tout';

  @override
  String get recording_lib_chip_person => 'Personne';

  @override
  String get recording_lib_chip_vehicle => 'Véhicule';

  @override
  String get recording_lib_chip_bike => 'Vélo';

  @override
  String get recording_lib_chip_animal => 'Animaux';

  @override
  String get recording_lib_chip_alert => 'Alerte';

  @override
  String get recording_lib_chip_critical => 'Critique';

  @override
  String get recording_lib_selected_count_zero => '0 sélectionné';

  @override
  String get recording_lib_no_recordings => 'Aucun enregistrement';

  @override
  String get recording_lib_filter_button => 'Filtre';

  @override
  String recording_lib_filter_button_active(Object arg1) {
    return 'Filtre · $arg1';
  }

  @override
  String get recording_lib_filter_sheet_title => 'Filtrer les enregistrements';

  @override
  String get recording_lib_filter_apply => 'Appliquer';

  @override
  String get recording_lib_filter_reset => 'Réinitialiser';

  @override
  String get recording_lib_filter_section_what => 'Quoi';

  @override
  String get recording_lib_filter_section_severity => 'Gravité';

  @override
  String get recording_lib_filter_section_type => 'Type';

  @override
  String get recording_lib_chip_type_normal => 'Normale';

  @override
  String get recording_lib_chip_type_proximity => 'Proximité';

  @override
  String get recording_lib_date_today => 'Aujourd\'hui';

  @override
  String get recording_lib_date_yesterday => 'Hier';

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
  String get recording_lib_pick_date => 'Choisissez une date';

  @override
  String get recording_lib_date_all_days => 'Tous les jours';

  @override
  String get recording_lib_type_all => 'Tous';

  @override
  String get cd_clear_date_filter => 'Afficher tous les jours';

  @override
  String get recording_lib_section_morning => 'Matin';

  @override
  String get recording_lib_section_afternoon => 'Après-midi';

  @override
  String get recording_lib_section_evening => 'Soir';

  @override
  String get recording_lib_section_night => 'Nuit';

  @override
  String get cd_previous_day => 'Jour précédent';

  @override
  String get cd_next_day => 'Jour suivant';

  @override
  String get cd_open_filters => 'Ouvrir les filtres';

  @override
  String get cd_clear_filter => 'Effacer le filtre';

  @override
  String get player_title_recording => 'Enregistrement';

  @override
  String get player_time_zero => '0:00';

  @override
  String get player_time_separator => ' / ';

  @override
  String get daemon_name_camera => 'Service caméra';

  @override
  String get daemon_name_surveillance => 'Service de surveillance';

  @override
  String get daemon_name_acc => 'Surveillance ACC';

  @override
  String get daemons_hero_title => 'Services d\'arrière-plan';

  @override
  String get daemons_count_pending => 'Chargement des services…';

  @override
  String daemons_count_fmt(Object arg1, Object arg2) {
    return '$arg1 de $arg2 en cours d\'exécution';
  }

  @override
  String get battery_health_title => 'Santé de la batterie';

  @override
  String get battery_health_unavailable => 'Non disponible';

  @override
  String get battery_health_unavailable_desc =>
      'L\'estimation de l\'état de la batterie n\'est pas disponible.';

  @override
  String soh_dialog_calibration_format(Object arg1, Object arg2) {
    return '$arg1% sur $arg2';
  }

  @override
  String get dialog_ok => 'OK';

  @override
  String recordings_deleted_count(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: 'Les enregistrements $arg1 supprimés',
      one: 'L\'enregistrement $arg1 est supprimé',
    );
    return '$_temp0';
  }

  @override
  String delete_recordings_title(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: 'Supprimer les enregistrements $arg1',
      one: 'Supprimer l\' enregistrement $arg1',
    );
    return '$_temp0';
  }

  @override
  String delete_recordings_message(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other:
          'Cela supprimera définitivement $arg1 enregistrements. Cette action est irréversible.',
      one:
          'Cela supprimera définitivement $arg1 enregistrement. Cette action est irréversible.',
    );
    return '$_temp0';
  }

  @override
  String toast_app_up_to_date(Object arg1) {
    return 'L\'application est mise à jour (v$arg1)';
  }

  @override
  String get toast_storage_permission_required =>
      'Autorisation de stockage requise pour les enregistrements';

  @override
  String get toast_url_copied_short => 'URL copié !';

  @override
  String get toast_camera_set_to_auto => 'La caméra est réglée sur Auto';

  @override
  String get toast_failed_to_save_short => 'Échec de sauvegarde';

  @override
  String toast_failed_with_message(Object arg1) {
    return 'Échec: $arg1';
  }

  @override
  String toast_camera_id_set(Object arg1) {
    return 'Caméra $arg1 définie — prochain cycle ACC';
  }

  @override
  String get toast_clearing_camera_config =>
      'Effacement de la configuration de la caméra…';

  @override
  String get toast_restarting_camera_daemon =>
      'Redémarrage du service caméra...';

  @override
  String get toast_camera_daemon_restarting =>
      'Service caméra en cours de redémarrage avec sonde complète';

  @override
  String get toast_camera_restart_failed =>
      'Configuration effacée mais le redémarrage du service a échoué. Veuillez redémarrer manuellement.';

  @override
  String toast_failed_with_message_x(Object arg1) {
    return 'Échec: $arg1';
  }

  @override
  String get toast_select_at_least_one_category =>
      'Sélectionnez au moins une catégorie';

  @override
  String toast_reset_failed_with_error(Object arg1) {
    return 'Réinitialisation ratée: $arg1';
  }

  @override
  String toast_traffic_monitor_changing(Object arg1) {
    return 'Moniteur de circulation $arg1...';
  }

  @override
  String get dialog_close => 'Fermer';

  @override
  String get dialog_reset => 'Réinitialiser';

  @override
  String get dialog_delete => 'Supprimer';

  @override
  String get dialog_save => 'Enregistrer';

  @override
  String get dialog_enable => 'Activer';

  @override
  String get dialog_disable => 'Désactiver';

  @override
  String get dialog_keep_enabled => 'Laisser activé';

  @override
  String get dialog_keep_disabled => 'Laisser désactivé';

  @override
  String get dialog_regenerate => 'Régénérer';

  @override
  String get dialog_reset_selected => 'Réinitialiser la sélection';

  @override
  String get dialog_reset_following_title => 'Réinitialiser ce qui suit ?';

  @override
  String dialog_reset_following_message(Object arg1) {
    return 'Cette action est irréversible.\n\n$arg1';
  }

  @override
  String get dialog_reset_complete_title => 'Réinitialisation terminée';

  @override
  String get dialog_traffic_cannot_check_title =>
      'Impossible de vérifier le statut';

  @override
  String get dialog_traffic_cannot_check_message =>
      'ADB n\'est pas connecté, et l\'application n\'a pas pu se reconnecter automatiquement.\n\nSur ce véhicule, l\'option habituelle « Débogage USB » dans les Options pour les développeurs ne suffit pas à elle seule : le réglage ADB sans fil (débogage réseau) propre à l\'unité centrale doit aussi être activé, et une mise à jour système peut le réinitialiser. Réactivez l\'ADB sans fil sur l\'unité centrale, ou connectez-vous en USB.\n\nL\'état se mettra à jour automatiquement une fois connecté.';

  @override
  String get dialog_traffic_disable_title =>
      'Désactiver le moniteur de circulation BYD ?';

  @override
  String get dialog_traffic_disable_message =>
      'Le BYD Traffic Monitor (com.byd.trafficmonitor) est une application système intégrée qui surveille en continu les conditions de circulation en arrière-plan.\n\nPourquoi le désactiver ?\n\n• Consomme des données mobiles (même à l’arrêt)\n• Utilise le processeur et la batterie en arrière-plan\n• Inutile si vous utilisez une autre application de navigation\n• Peut gêner l’usage réseau de la dashcam\n\nLe désactiver est sans risque : cela n’affecte que la couche trafic intégrée à la carte. La navigation, le Bluetooth et toutes les autres fonctions de la voiture restent inchangés.\n\nUn redémarrage forcé est nécessaire après la désactivation (maintenez le bouton de la console centrale 5 secondes).';

  @override
  String get dialog_traffic_enable_title =>
      'Réactiver le moniteur de circulation BYD ?';

  @override
  String get dialog_traffic_enable_message =>
      'Le moniteur de trafic BYD est actuellement désactivé.\n\nLe réactiver permettra de restaurer la superposition de trafic intégrée sur la carte de navigation.Notez qu\'il fonctionnera en arrière-plan et consommera des données mobiles.\n\nUn redémarrage dur est nécessaire après activation (rester le bouton de la console centrale 5 secondes).';

  @override
  String dialog_traffic_status_title(Object arg1) {
    return 'Moniteur de circulation $arg1';
  }

  @override
  String get dialog_traffic_reboot_message =>
      'Le changement a été appliqué.\n\nS\'il vous plaît effectuer un redémarrage dur maintenant:\nAppuyez et maintenez le bouton de la console centrale pendant 5 secondes.';

  @override
  String get traffic_monitor_loading =>
      'Moniteur de circulation: vérification...';

  @override
  String get traffic_monitor_tap_to_check =>
      'Moniteur de circulation (cliquez pour vérifier)';

  @override
  String get reset_label_trips => 'Trajets';

  @override
  String get reset_label_soc_history => 'L\'historique de la SoC + 12V';

  @override
  String get reset_label_recordings => 'Enregistrements';

  @override
  String get reset_label_sentry_events => 'Événements de surveillance';

  @override
  String get reset_label_proximity => 'Enregistrements de proximité';

  @override
  String get reset_label_trip_files => 'Fichiers de télémétrie de voyage';

  @override
  String get dialog_regenerate_token_title => 'Régénérer le jeton';

  @override
  String get dialog_regenerate_token_message =>
      'Cela invalidera le jeton actuel. Toutes les sessions actives seront déconnectées. Continuer ?';

  @override
  String get toast_token_regenerated_logged_out =>
      'Nouveau jeton généré. Toutes les sessions ont été déconnectées.';

  @override
  String get toast_token_regenerated_restart =>
      'Jeton régénéré. Les services devront peut-être redémarrer pour l\'appliquer.';

  @override
  String get toast_token_regenerated_no_notify =>
      'Jeton régénéré. Impossible de notifier le service en arrière-plan.';

  @override
  String get toast_token_regenerated => 'Le jeton régénéré';

  @override
  String get dashboard_waiting_url => 'En attendant le tunnel URL...';

  @override
  String dashboard_daemons_running(Object arg1, Object arg2) {
    return '$arg1/$arg2 en cours';
  }

  @override
  String get clip_label_access_code => 'Code d\'accès';

  @override
  String get clip_label_url => 'URL';

  @override
  String toast_no_config_needed(Object arg1) {
    return 'Aucune configuration n\'est nécessaire pour $arg1';
  }

  @override
  String get toast_token_cannot_be_empty => 'Le jeton ne peut pas être vide';

  @override
  String toast_fetching_log(Object arg1) {
    return 'Récupération du journal $arg1…';
  }

  @override
  String get toast_log_empty_or_missing =>
      'Fichier journalier est vide ou non trouvé';

  @override
  String get toast_log_empty => 'Le fichier journalier est vide';

  @override
  String toast_log_save_failed(Object arg1) {
    return 'Échec de sauvegarde du journal: $arg1';
  }

  @override
  String get toast_log_not_found =>
      'Fichier journalier non trouvé ou illégable';

  @override
  String log_share_title(Object arg1, Object arg2) {
    return 'Journal $arg1 - $arg2';
  }

  @override
  String log_share_chooser(Object arg1) {
    return 'Partager le journal $arg1';
  }

  @override
  String log_header_title(Object arg1) {
    return '=== Journal $arg1 ===';
  }

  @override
  String log_header_source(Object arg1) {
    return 'Source: $arg1';
  }

  @override
  String log_header_exported(Object arg1) {
    return 'Exporté: $arg1';
  }

  @override
  String log_header_truncated(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other:
          'REMARQUE : journal tronqué aux 10000 dernières lignes (total : $arg1 lignes)',
      one:
          'REMARQUE : journal tronqué aux 10000 dernières lignes (total : $arg1 ligne)',
    );
    return '$_temp0';
  }

  @override
  String toast_cannot_play_video(Object arg1) {
    return 'Impossible de lire la vidéo : $arg1';
  }

  @override
  String get dialog_delete_recording_title => 'Supprimer l\'enregistrement';

  @override
  String dialog_delete_recording_message(Object arg1) {
    return 'Supprimer $arg1 ?\nCette action est irréversible.';
  }

  @override
  String get toast_recording_deleted => 'Enregistrement supprimé';

  @override
  String get toast_recording_delete_failed =>
      'Échec de la suppression de l’enregistrement';

  @override
  String toast_batch_delete_partial(Object arg1, Object arg2) {
    return '$arg1 supprimé, $arg2 échoué';
  }

  @override
  String get play_with_chooser => 'Joue avec';

  @override
  String setup_version_banner(Object arg1) {
    return 'Mis à jour à v$arg1 — reconfirmer le démarrage automatique, BYD l\'efface à chaque installation';
  }

  @override
  String get setup_overlay_already_granted => 'Déjà accordé';

  @override
  String camera_current_manual(Object arg1) {
    return 'Actuel: appareil photo $arg1 (manuel)';
  }

  @override
  String get camera_current_auto_label => 'Actuel: Auto';

  @override
  String get soh_estimation_active => 'Activité de l\'estimation';

  @override
  String get soh_oem_readout =>
      'Lecture SOH du véhicule — en attente de l\'estimation calculée';

  @override
  String get soh_nominal_baseline =>
      'Référence nominale — en attente de données SOH fiables';

  @override
  String get soh_no_estimate_yet =>
      'Pas encore d\'estimation — attendant les données';

  @override
  String recording_lib_selected_count(Object arg1) {
    return '$arg1 sélectionné';
  }

  @override
  String get video_player_playback_error => 'Erreur de lecture';

  @override
  String get video_player_no_events => 'Aucun événement';

  @override
  String get daemon_configuration_required => 'Configuration requise';

  @override
  String daemon_configuration_message(Object arg1) {
    return '$arg1';
  }

  @override
  String get nav_page_video_player => 'Le lecteur vidéo';

  @override
  String get status_overlay_notif_title => 'BladeWatch État';

  @override
  String get status_overlay_notif_text => 'Couche de statut active';

  @override
  String get rail_dashboard => 'Tableau de bord';

  @override
  String get rail_live => 'En direct';

  @override
  String get rail_recordings => 'Enregistrements';

  @override
  String get rail_vehicle => 'Véhicule';

  @override
  String get rail_trips => 'Trajets';

  @override
  String get rail_location => 'Position';

  @override
  String get rail_diagnostics => 'Diagnostics';

  @override
  String get rail_settings => 'Paramètres';

  @override
  String get settings_section_appearance => 'L\'apparence';

  @override
  String get settings_section_recording => 'Enregistrement';

  @override
  String get settings_section_surveillance => 'Surveillance';

  @override
  String get settings_section_daemons => 'Services';

  @override
  String get settings_section_privacy => 'Confidentialité et données';

  @override
  String get settings_section_trips => 'Trajets';

  @override
  String get settings_section_trips_subtitle =>
      'Tarifs, unité de distance et emplacement de stockage des trajets';

  @override
  String get settings_section_overlay => 'Couche de statut';

  @override
  String get settings_overlay_subtitle =>
      'Choisissez les segments de la pilule d\'état flottante qui restent visibles.';

  @override
  String get settings_overlay_camera_title => 'Indicateur de caméra';

  @override
  String get settings_overlay_camera_subtitle =>
      'Afficher le badge REC / PROX pendant que l\'enregistrement est actif.';

  @override
  String get settings_overlay_trip_title => 'Indique Trip';

  @override
  String get settings_overlay_trip_subtitle =>
      'Montrez le badge TRIP pendant que la détection des voyages est en cours.';

  @override
  String get settings_section_about => 'À propos';

  @override
  String get settings_subrail_overline => 'Réglages';

  @override
  String get cd_settings_subrail => 'Barre latérale des paramètres';

  @override
  String get settings_privacy_title => 'Confidentialité et données';

  @override
  String get settings_privacy_body =>
      'La réinitialisation efface l\'index d\'enregistrement, les identifiants en cache, l\'état des services et les préférences sur l\'appareil. Cette action est irréversible.';

  @override
  String get settings_privacy_restore_head_unit =>
      'Restaurer les réglages de l\'écran central';

  @override
  String get settings_privacy_restore_head_unit_desc =>
      'À utiliser avant de désinstaller BladeWatch. Rétablit les réglages de maintien en éveil, de veille Wi-Fi, de Doze et d\'accessibilité. BladeWatch les applique de nouveau à son prochain démarrage.';

  @override
  String settings_privacy_restore_head_unit_unknown(Object keys) {
    return 'Valeur d\'origine inconnue, laissée telle quelle : $keys';
  }

  @override
  String get settings_about_title => 'À propos de BladeWatch';

  @override
  String get settings_about_version_label => 'La version';

  @override
  String get settings_about_package_label => 'Construire';

  @override
  String get settings_about_support_section => 'Poussé par des gens comme toi';

  @override
  String get settings_about_support_share_title =>
      'Parlez-en à un autre propriétaire';

  @override
  String get settings_about_support_share_value =>
      'Chaque lien partagé aide un autre propriétaire de BYD à découvrir BladeWatch.';

  @override
  String get settings_about_support_share_message =>
      'Consultez BladeWatch — surveillance open source et dashcam pour BYD: https://bladewatch-5lc.pages.dev/';

  @override
  String get settings_about_support_share_chooser => 'Partagez le surpoids';

  @override
  String get settings_about_open_link_failed => 'Impossible d’ouvrir le lien.';

  @override
  String settings_about_open_link_copied(Object arg1) {
    return 'Aucun navigateur n\'a été trouvé. URL copié: $arg1';
  }

  @override
  String get settings_about_support_kofi_title => 'Fuel la prochaine version';

  @override
  String get settings_about_support_kofi_value =>
      'Un café sur Ko-Fi fait venir les engagements de fin de soirée.';

  @override
  String get settings_about_support_kofi_url => 'https://ko-fi.com/E1E71XALHX';

  @override
  String get settings_about_license_title => 'Licence';

  @override
  String get settings_about_license_value =>
      'MIT — open source. Appuyez pour voir le texte complet.';

  @override
  String get settings_about_source_title => 'Code source';

  @override
  String get settings_about_source_value =>
      'github.com/yash-srivastava/BladeWatch-release';

  @override
  String get settings_about_license_url =>
      'https://github.com/yash-srivastava/BladeWatch-release/blob/main/LICENSE';

  @override
  String get settings_about_source_url =>
      'https://github.com/yash-srivastava/BladeWatch-release';

  @override
  String get settings_about_star_title => 'Faites une sur GitHub';

  @override
  String get settings_about_star_value =>
      'Ça prend une seconde, ça veut dire beaucoup.';

  @override
  String get settings_about_star_url =>
      'https://github.com/yash-srivastava/BladeWatch-release';

  @override
  String get settings_about_thanks_title => 'Merci';

  @override
  String get settings_about_thanks_subtitle =>
      'Conçu avec l\'aide de contributeurs et de soutiens.';

  @override
  String get settings_about_contributors_title => 'Contributeurs';

  @override
  String get settings_about_supporters_title => 'Soutiens';

  @override
  String get settings_about_thanks_empty =>
      'La liste se remplit au fur et à mesure que des gens participent.';

  @override
  String get settings_theme_label => 'Thème';

  @override
  String get settings_theme_auto => 'Auto (suivre le système)';

  @override
  String get settings_theme_light => 'Clair';

  @override
  String get settings_theme_dark => 'Sombre';

  @override
  String get settings_language_label => 'La langue';

  @override
  String get settings_drive_side_label => 'Côté de navigation';

  @override
  String get settings_drive_side_subtitle =>
      'Choisissez de quel côté de l\'écran apparaît le menu de navigation.';

  @override
  String get settings_drive_side_left => 'Gauche';

  @override
  String get settings_drive_side_left_hint => 'LHD · par défaut';

  @override
  String get settings_drive_side_right => 'Droite';

  @override
  String get settings_drive_side_right_hint => 'Véhicules RHD';

  @override
  String get settings_drive_side_auto => 'Automatique';

  @override
  String get settings_drive_side_auto_hint => 'Détecter depuis le véhicule';

  @override
  String get settings_drive_side_caption_left => 'Navigation à gauche';

  @override
  String get settings_drive_side_caption_right => 'Navigation à droite';

  @override
  String get settings_drive_side_caption_auto_left =>
      'Auto — le véhicule indique une conduite à gauche';

  @override
  String get settings_drive_side_caption_auto_right =>
      'Auto — le véhicule indique une conduite à droite';

  @override
  String get settings_drive_side_caption_auto_unknown =>
      'Auto — véhicule indisponible, à gauche par défaut';

  @override
  String get recordings_title => 'Enregistrements';

  @override
  String get recordings_segment_dashcam => 'Dashcam';

  @override
  String get recordings_segment_surveillance => 'Surveillance';

  @override
  String get recordings_action_settings => 'Paramètres';

  @override
  String recordings_summary_format(Object arg1, Object arg2, Object arg3) {
    return '$arg1 aujourd\'hui · $arg2 total · $arg3';
  }

  @override
  String recordings_segment_dashcam_count(Object arg1) {
    return 'Dashcam · $arg1';
  }

  @override
  String recordings_segment_surveillance_count(Object arg1) {
    return 'Surveillance · $arg1';
  }

  @override
  String get recordings_summary_pending => '—';

  @override
  String get recordings_preview_placeholder_title =>
      'Sélectionnez un enregistrement';

  @override
  String get recordings_preview_placeholder_body =>
      'Appuyez sur n\'importe quel élément à gauche pour le lire.';

  @override
  String get diagnostics_section_adb_console => 'Console ADB';

  @override
  String get diagnostics_section_traffic => 'Moniteur de circulation';

  @override
  String get diagnostics_section_camera_probe => 'Sonde de la caméra';

  @override
  String get diagnostics_section_battery => 'Santé de la batterie';

  @override
  String get diagnostics_section_performance => 'Performances';

  @override
  String get diagnostics_hero_title => 'Diagnostics du système';

  @override
  String get diagnostics_hero_subtitle =>
      'La santé en direct, les journaux et les sondes pour l\'appareil.';

  @override
  String get diagnostics_health_clear => 'Aucun problème';

  @override
  String get diagnostics_health_section => 'Santé';

  @override
  String get diagnostics_health_network => 'Réseau';

  @override
  String get diagnostics_health_storage => 'Stockage';

  @override
  String get diagnostics_health_camera => 'Une caméra';

  @override
  String get diagnostics_health_battery => 'Batterie';

  @override
  String get diagnostics_metric_pending => '—';

  @override
  String get diagnostics_metric_online => 'En ligne';

  @override
  String diagnostics_network_data_usage_line(Object arg1) {
    return '$arg1 ce mois-ci';
  }

  @override
  String get diagnostics_tunnel_state_online => 'En ligne';

  @override
  String get diagnostics_tunnel_state_offline => 'Hors ligne';

  @override
  String get diagnostics_tunnel_state_connecting => 'Connexion';

  @override
  String get diagnostics_network_mobile => 'Mobile';

  @override
  String get diagnostics_network_ethernet => 'Éthernet';

  @override
  String get diagnostics_network_offline => 'Hors ligne';

  @override
  String diagnostics_storage_used_line(num arg1, Object arg2) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 clips · $arg2 utilisés',
      one: '$arg1 clip · $arg2 utilisés',
    );
    return '$_temp0';
  }

  @override
  String diagnostics_storage_free_line(Object arg1) {
    return '$arg1 libre';
  }

  @override
  String get diagnostics_logs_card_title => 'Registre d\' événement en direct';

  @override
  String get diagnostics_logs_card_subtitle =>
      'Retour en continu des services en cours d\'exécution.';

  @override
  String get diagnostics_tools_section => 'Outils';

  @override
  String get diagnostics_traffic_subtitle =>
      'Regardez le débit du réseau en direct.';

  @override
  String get diagnostics_camera_probe_subtitle =>
      'Inspectez les flux de caméras connectés.';

  @override
  String get diagnostics_adb_subtitle => 'Ouvrez le terminal de l\'appareil.';

  @override
  String get diagnostics_battery_subtitle =>
      'Inspectez la cellule SOH et emballez les statistiques.';

  @override
  String get diagnostics_settings_subtitle =>
      'Les préférences de l\'application, le thème et la langue.';

  @override
  String get settings_action_reset_data => 'Réinitialiser les données…';

  @override
  String get cd_brand_logo => 'BladeWatch';

  @override
  String get dashboard_hero_headline => 'En veille active';

  @override
  String get dashboard_subtitle_all_systems => 'Tous les systèmes en ligne';

  @override
  String dashboard_subtitle_some_offline(Object arg1, Object arg2) {
    return '$arg1 des services en ligne de $arg2';
  }

  @override
  String get dashboard_subtitle_no_tunnel => 'Accès à distance hors connexion';

  @override
  String get dashboard_metric_recordings =>
      'Les enregistrements d\' aujourd\'hui';

  @override
  String get dashboard_metric_storage => 'Stockage utilisé';

  @override
  String get dashboard_metric_tunnel => 'Accès à distance';

  @override
  String get dashboard_metric_services => 'Services d\'arrière-plan';

  @override
  String get dashboard_metric_value_pending => '—';

  @override
  String get dashboard_metric_vehicle => 'Véhicule';

  @override
  String get dashboard_chip_recording_active => 'Enregistrement';

  @override
  String get dashboard_chip_recording_idle => 'Inactif';

  @override
  String get dashboard_vehicle_tap_to_set => 'Appuyez pour définir';

  @override
  String dashboard_vehicle_summary(Object arg1, Object arg2) {
    return '$arg1 kWh · $arg2';
  }

  @override
  String get vehicle_dialog_title => 'Réglage de la capacité de la batterie';

  @override
  String get vehicle_dialog_model_label => 'Modèle';

  @override
  String get vehicle_dialog_save => 'Enregistrer';

  @override
  String get settings_recording_tab_status => 'État';

  @override
  String get settings_recording_tab_capture => 'Capture';

  @override
  String get settings_recording_tab_quality => 'Qualité';

  @override
  String get settings_recording_tab_storage => 'Stockage';

  @override
  String get settings_recording_status_title => 'État de l\'enregistrement';

  @override
  String get settings_recording_status_current_state => 'État actuel';

  @override
  String get settings_recording_status_today_count => 'Enregistrements du jour';

  @override
  String get settings_recording_mode_title =>
      'Mode d\'enregistrement (contact mis)';

  @override
  String get settings_recording_mode_description =>
      'Choisissez quand la dashcam doit enregistrer pendant la conduite.';

  @override
  String get settings_recording_mode_none_label => 'Aucun (par défaut)';

  @override
  String get settings_recording_mode_none_desc =>
      'Aucun enregistrement — la surveillance fonctionne toujours';

  @override
  String get settings_recording_mode_continuous_label => 'Continu';

  @override
  String get settings_recording_mode_continuous_desc =>
      'Enregistrer en permanence pendant la conduite';

  @override
  String get settings_recording_mode_drive_label => 'Mode conduite';

  @override
  String get settings_recording_mode_drive_desc =>
      'Enregistrer uniquement quand le véhicule est en mouvement';

  @override
  String get settings_recording_mode_proximity_label => 'Garde de proximité';

  @override
  String get settings_recording_mode_proximity_desc =>
      'Enregistrer quand un mouvement est détecté';

  @override
  String get settings_recording_limit_title => 'Limite d\'enregistrement';

  @override
  String get settings_recording_limit_description =>
      'Durée maximale par fichier. Les enregistrements sont découpés en nouveaux fichiers à cet intervalle.';

  @override
  String settings_recording_limit_minutes(Object arg1) {
    return '$arg1 min';
  }

  @override
  String get settings_recording_priority_title => 'Priorité d\'enregistrement';

  @override
  String get settings_recording_priority_description =>
      'Comment l\'enregistrement gère une coupure de courant soudaine.';

  @override
  String get settings_recording_priority_performance_label => 'Performance';

  @override
  String get settings_recording_priority_performance_desc =>
      'Utilise moins de CPU. En cas de coupure de courant soudaine, le segment d\'enregistrement en cours (jusqu\'à votre limite d\'enregistrement) peut être perdu.';

  @override
  String get settings_recording_priority_reliability_label => 'Fiabilité';

  @override
  String get settings_recording_priority_reliability_desc =>
      'Utilise un peu plus de CPU pour enregistrer plus souvent. En cas de coupure de courant soudaine, au plus environ une minute peut être perdue.';

  @override
  String get settings_recording_overlay_fields_title =>
      'Champs de superposition';

  @override
  String get settings_recording_overlay_fields_description =>
      'Choisissez ce qui apparaît dans la superposition incrustée sur les enregistrements continus.';

  @override
  String get settings_recording_overlay_field_speed => 'Vitesse';

  @override
  String get settings_recording_overlay_field_gear => 'Vitesse engagée';

  @override
  String get settings_recording_overlay_field_turn_signal_left =>
      'Clignotant gauche';

  @override
  String get settings_recording_overlay_field_turn_signal_right =>
      'Clignotant droit';

  @override
  String get settings_recording_overlay_field_brake_pedal => 'Pédale de frein';

  @override
  String get settings_recording_overlay_field_accel_pedal =>
      'Pédale d\'accélérateur';

  @override
  String get settings_recording_overlay_field_seatbelt_driver =>
      'Ceinture conducteur';

  @override
  String get settings_recording_overlay_field_seatbelt_passenger =>
      'Ceinture passager';

  @override
  String get settings_recording_overlay_field_timestamp => 'Date et heure';

  @override
  String get settings_recording_quality_title => 'Qualité d\'enregistrement';

  @override
  String get settings_recording_storage_title => 'Stockage des enregistrements';

  @override
  String get settings_recording_storage_confirm_title =>
      'Supprimer les enregistrements ?';

  @override
  String settings_recording_storage_confirm_message(num arg1, Object arg2) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: 'Cela supprimera $arg1 enregistrements ($arg2).',
      one: 'Cela supprimera $arg1 enregistrement ($arg2).',
    );
    return '$_temp0';
  }

  @override
  String get settings_recording_storage_confirm_unknown_title =>
      'Impact inconnu';

  @override
  String get settings_recording_storage_confirm_unknown_message =>
      'Impossible de déterminer ce que cette modification supprimerait. Réduire la limite peut supprimer des enregistrements existants.';

  @override
  String get settings_recording_storage_location_label =>
      'Emplacement de stockage';

  @override
  String get settings_recording_storage_internal => 'Interne';

  @override
  String get settings_recording_storage_sd_card => 'Carte SD';

  @override
  String get settings_recording_storage_sd_card_na => 'Carte SD (N/D)';

  @override
  String get settings_recording_storage_sd_mount_failed_title =>
      'La carte SD ne s\'est pas montée';

  @override
  String get settings_recording_storage_limit_label =>
      'Limite de stockage — supprime automatiquement les plus anciens une fois atteinte';

  @override
  String get settings_recording_storage_usage_label =>
      'Utilisation du stockage';

  @override
  String get settings_recording_storage_files_label => 'Fichiers';

  @override
  String settings_recording_storage_usage(Object arg1, Object arg2) {
    return '$arg1 utilisés / limite $arg2';
  }

  @override
  String settings_recording_storage_files(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 enregistrements',
      one: '$arg1 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get settings_recording_storage_path_label => 'Chemin';

  @override
  String get settings_recording_storage_sd_free_label =>
      'Espace libre carte SD';

  @override
  String get settings_recording_storage_internal_free_label =>
      'Espace interne libre';

  @override
  String get settings_recording_format_title => 'Formater le lecteur externe';

  @override
  String get settings_recording_format_warning =>
      'Efface définitivement TOUTES les données de la carte SD ou de la clé USB.';

  @override
  String get settings_recording_format_confirm =>
      'Appuyez à nouveau — TOUTES les données seront EFFACÉES';

  @override
  String get settings_recording_format_running =>
      'Formatage en cours… veuillez patienter';

  @override
  String get settings_recording_format_button => 'Formater carte SD/USB';

  @override
  String get settings_recording_format_no_drive =>
      'Aucun lecteur amovible trouvé';

  @override
  String settings_recording_format_success(Object arg1) {
    return 'Formatage réussi. Nouveau chemin : $arg1';
  }

  @override
  String get settings_recording_sync_title => 'Catalogue de la base de données';

  @override
  String get settings_recording_sync_description =>
      'Réconcilier l\'index des enregistrements avec les fichiers sur le disque.';

  @override
  String get settings_recording_sync_running => 'Synchronisation…';

  @override
  String get settings_recording_sync_button =>
      'Synchroniser la base de données';

  @override
  String settings_recording_sync_success(Object arg1, Object arg2) {
    return 'Synchronisé : +$arg1 -$arg2';
  }

  @override
  String get settings_recording_sync_in_progress =>
      'Synchronisation déjà en cours';

  @override
  String settings_recording_sync_failed(Object arg1) {
    return 'Échec de la synchronisation : $arg1';
  }

  @override
  String get settings_recording_apply_button => 'Appliquer les modifications';

  @override
  String get settings_recording_dismiss => 'Ignorer';

  @override
  String settings_daemons_toggle_unsupported(Object arg1) {
    return 'Démarrer/arrêter $arg1 n’est pas encore pris en charge';
  }

  @override
  String dashboard_metric_storage_chip(Object arg1, Object arg2) {
    return '$arg1 utilisé · $arg2 libre';
  }

  @override
  String get dashboard_metric_storage_chip_pending => 'Stockage —';

  @override
  String get dashboard_tunnel_offline => 'Hors ligne';

  @override
  String get dashboard_tunnel_online => 'En ligne';

  @override
  String get dashboard_tunnel_connecting => 'Connexion…';

  @override
  String get dashboard_trips_this_week => 'Cette semaine';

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
  String get dashboard_trips_label_trips => 'Trajets';

  @override
  String get dashboard_trips_label_distance => 'Distance';

  @override
  String get dashboard_trips_label_time => 'Temps de conduite';

  @override
  String get dashboard_week_battery => 'Batterie';

  @override
  String get dashboard_week_elec_range => 'Autonomie électrique';

  @override
  String get dashboard_week_fuel => 'Carburant';

  @override
  String get dashboard_week_fuel_range => 'Autonomie carburant';

  @override
  String get dashboard_trips_no_data => 'Aucun trajet enregistré cette semaine';

  @override
  String get dashboard_trips_loading => 'Chargement…';

  @override
  String get dashboard_trips_view_all => 'Voir tous les trajets';

  @override
  String get dashboard_action_live => 'Vue en direct';

  @override
  String get dashboard_action_live_subtitle => 'Ouvrir la vue caméra';

  @override
  String get dashboard_action_recordings => 'Enregistrements';

  @override
  String get dashboard_action_settings => 'Paramètres';

  @override
  String get dashboard_action_settings_subtitle => 'Préférences et sur';

  @override
  String get settings_hero_title => 'Paramètres';

  @override
  String get settings_hero_overline => 'Le dépassement';

  @override
  String get settings_hero_subtitle =>
      'Ajustez l\'apparence, l\'enregistrement, la surveillance et les données sur l\'appareil.';

  @override
  String get settings_overline_preferences => 'Préférences';

  @override
  String get settings_overline_about_data => 'DONNÉES';

  @override
  String get settings_quick_theme_label => 'Thème';

  @override
  String get settings_quick_language_label => 'La langue';

  @override
  String get settings_section_recording_subtitle =>
      'Buffers pré/après, codec, limites de stockage.';

  @override
  String get settings_section_surveillance_subtitle =>
      'Horaire, sensibilité au mouvement, détection d\'objets.';

  @override
  String get settings_section_daemons_subtitle =>
      'Accès à distance (Pear) et services en arrière-plan.';

  @override
  String get settings_about_row_title => 'À propos de BladeWatch';

  @override
  String get settings_about_row_subtitle =>
      'La version, la licence, le développement de support.';

  @override
  String get settings_reset_row_subtitle =>
      'Des enregistrements clairs, des événements, ou tous les caches.';

  @override
  String settings_footer_format(Object arg1, Object arg2) {
    return 'BladeWatch $arg1 · $arg2';
  }

  @override
  String get settings_appearance_subtitle =>
      'Thème, langage et préférences visuelles.';

  @override
  String get settings_theme_active_auto_caption =>
      'Auto suit votre thème système.';

  @override
  String get settings_theme_active_light_caption =>
      'Le thème clair est toujours actif.';

  @override
  String get settings_theme_active_dark_caption =>
      'Le thème sombre est toujours actif.';

  @override
  String settings_language_count_format(Object arg1, Object arg2) {
    return '$arg1 langues sur $arg2 disponibles';
  }

  @override
  String get settings_language_card_title => 'Langage d\'affichage';

  @override
  String get settings_privacy_stance_title => 'En périphérique par défaut';

  @override
  String get settings_privacy_stance_body =>
      'BladeWatch fonctionne entièrement sur l\'unité principale. Aucune télémétrie ne sort de votre voiture sauf par les tunnels et les intégrations que vous configurez explicitement.';

  @override
  String get settings_privacy_overline_storage => 'RÉPORTATION locale';

  @override
  String get settings_privacy_overline_reset => 'Réinitialisation des données';

  @override
  String get settings_privacy_storage_clips_label => 'Clips sur le disque';

  @override
  String get settings_privacy_storage_size_label => 'Taille totale';

  @override
  String get settings_privacy_storage_unavailable => 'Pas disponible';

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
      'Choisissez des catégories : enregistrements, événements, configurations des services, télémétrie en cache...';

  @override
  String get settings_developer_overline => 'DÉVELOPPEUR';

  @override
  String get settings_developer_timing_logs_title =>
      'Journaux de chronométrage des services';

  @override
  String get settings_developer_timing_logs_subtitle =>
      'Enregistre les repères de temps écoulé pendant le démarrage des services. Désactivez en usage normal pour garder logcat propre.';

  @override
  String get settings_developer_debug_logs_title =>
      'Journaux de débogage développeur';

  @override
  String get settings_developer_debug_logs_subtitle =>
      'Enregistre tous les événements de cycle de vie des Activity et Fragment ainsi que les étapes de démarrage dans /storage/emulated/0/BladeWatch/data/debug_app.log. Les plantages sont toujours capturés. Désactivé par défaut.';

  @override
  String diagnostics_camera_value_camera_n(Object arg1) {
    return 'Caméra $arg1';
  }

  @override
  String diagnostics_camera_value_camera_n_manual(Object arg1) {
    return 'L\'appareil photo $arg1 (manuel)';
  }

  @override
  String get diagnostics_camera_value_probing => 'Détection…';

  @override
  String get diagnostics_camera_value_offline => 'Hors ligne';

  @override
  String diagnostics_battery_value_soh(Object arg1) {
    return '$arg1%';
  }

  @override
  String get diagnostics_battery_value_pending => 'Données en attente';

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
      other: '$arg1 clips · $arg2 enregistrés',
      one: '$arg1 clip · $arg2 enregistrés',
    );
    return '$_temp0';
  }

  @override
  String get vehicle_tab_trunk => 'Coffre';

  @override
  String get vehicle_tab_climate => 'Climatisation';

  @override
  String get vehicle_tab_windows => 'Fenêtres';

  @override
  String get vehicle_tab_lights => 'Lumières';

  @override
  String get vehicle_tab_adas => 'ADAS';

  @override
  String get vehicle_control_charging_tab => 'Chargement';

  @override
  String get vehicle_locked => 'Verrouillé';

  @override
  String get vehicle_unlocked => 'Déverrouillé';

  @override
  String get vehicle_range_label => 'Autonomie';

  @override
  String get vehicle_data_unavailable => 'Données du véhicule indisponibles.';

  @override
  String get vehicle_action_failed =>
      'Action échouée. Vérifiez la connexion au véhicule.';

  @override
  String get vehicle_open_trunk => 'Ouvrir le coffre';

  @override
  String get vehicle_close_trunk => 'Fermer le coffre';

  @override
  String get vehicle_trunk_info_open =>
      'Ouvrir le coffre déverrouillera d\'abord la voiture.';

  @override
  String get vehicle_ac_on => 'AC activé';

  @override
  String get vehicle_ac_off => 'AC désactivé';

  @override
  String get vehicle_max_cooling_on => 'Refroidissement max : ACTIVÉ';

  @override
  String get vehicle_max_cooling_off => 'Refroidissement max : DÉSACTIVÉ';

  @override
  String get vehicle_screen_on => 'Écran : ACTIVÉ';

  @override
  String get vehicle_screen_off => 'Écran : DÉSACTIVÉ';

  @override
  String get vehicle_media_volume_label => 'Volume média';

  @override
  String get vehicle_media_mute => 'Muet';

  @override
  String get vehicle_media_muted => 'En sourdine';

  @override
  String get vehicle_front_defrost => 'Dégivrage avant';

  @override
  String get vehicle_rear_defrost => 'Dégivrage arrière';

  @override
  String get vehicle_temp_label => 'Température';

  @override
  String get vehicle_fan_speed_label => 'Vitesse du ventilateur';

  @override
  String vehicle_fan_level(Object arg1) {
    return 'Niveau $arg1';
  }

  @override
  String vehicle_outside_temp_fmt(Object arg1) {
    return 'Extérieur : $arg1°C';
  }

  @override
  String get vehicle_all_windows => 'Toutes les fenêtres';

  @override
  String get vehicle_window_awake_note =>
      'Fonctionne uniquement lorsque le véhicule est éveillé.';

  @override
  String get vehicle_window_front_left => 'Avant gauche';

  @override
  String get vehicle_window_front_right => 'Avant droite';

  @override
  String get vehicle_window_rear_left => 'Arrière gauche';

  @override
  String get vehicle_window_rear_right => 'Arrière droite';

  @override
  String get vehicle_window_close => 'Fermer';

  @override
  String get vehicle_window_close_vent => 'Fermer l\'aération';

  @override
  String get vehicle_window_vent_12 => 'Aération 12%';

  @override
  String get vehicle_window_open_all => 'Tout ouvrir';

  @override
  String get vehicle_sunroof => 'Toit ouvrant';

  @override
  String get vehicle_sunshade => 'Pare-soleil';

  @override
  String get vehicle_btn_drl_title => 'Lumières de jour';

  @override
  String get vehicle_btn_slw_title => 'Avertissement de limite de vitesse';

  @override
  String get vehicle_control_section_charge_cap => 'Limite de charge';

  @override
  String get vehicle_charge_cap_not_supported =>
      'La limite de charge n\'est pas prise en charge par ce véhicule.';

  @override
  String get vehicle_charge_limit_label => 'Limite de charge';

  @override
  String get vehicle_enable_charge_limit => 'Activer la limite de charge';

  @override
  String get vehicle_charge_limit_range => 'Minimum 50 %, maximum 100 %';

  @override
  String get vehicle_tyre_no_signal => 'AUCUN SIGNAL';

  @override
  String get vehicle_tyre_slow_leak => 'FUITE LENTE';

  @override
  String get vehicle_tyre_fast_leak => 'FUITE RAPIDE';

  @override
  String get vehicle_tyre_low => 'BASSE';

  @override
  String get vehicle_tyre_high => 'ÉLEVÉE';

  @override
  String get vehicle_tyre_ok => 'OK';

  @override
  String get vehicle_tyre_check_pressure => 'Vérifier la pression';

  @override
  String get vehicle_toggle_on => 'ACTIVÉ';

  @override
  String get vehicle_toggle_off => 'DÉSACTIVÉ';

  @override
  String get vehicle_err_climate_control => 'Échec de la climatisation.';

  @override
  String get vehicle_err_max_cooling => 'Échec du refroidissement max.';

  @override
  String get vehicle_err_drl_control =>
      'Échec de la commande des feux de jour.';

  @override
  String get vehicle_err_slw_control => 'Échec de la commande ADAS.';

  @override
  String get vehicle_err_charge_limit_toggle =>
      'Échec du basculement de la limite de charge.';

  @override
  String vehicle_a11y_decrease_fmt(Object arg1) {
    return 'Diminuer $arg1';
  }

  @override
  String vehicle_a11y_increase_fmt(Object arg1) {
    return 'Augmenter $arg1';
  }

  @override
  String get vehicle_stale_connecting => 'Connexion…';

  @override
  String get vehicle_appearance_model_title => 'Sélectionner le modèle';

  @override
  String get vehicle_appearance_custom_color => 'Couleur personnalisée';

  @override
  String vehicle_status_charge_fmt(Object arg1) {
    return 'Charge : $arg1%';
  }

  @override
  String vehicle_status_range_fmt(Object arg1) {
    return 'Autonomie : $arg1 km';
  }

  @override
  String vehicle_status_fuel_fmt(Object arg1) {
    return 'Carburant : $arg1%';
  }

  @override
  String vehicle_status_fuel_range_fmt(Object arg1) {
    return 'Autonomie carburant : $arg1 km';
  }

  @override
  String get vehicle_status_charge_unknown => 'Charge : —';

  @override
  String get vehicle_status_range_unknown => 'Autonomie : —';

  @override
  String get startup_subtitle => 'Préparation de votre dashcam';

  @override
  String get startup_header_preparing => 'Préparation en cours…';

  @override
  String get startup_header_starting => 'Démarrage…';

  @override
  String get startup_header_verifying => 'Presque prêt…';

  @override
  String get startup_header_ready => 'Tout est prêt';

  @override
  String get startup_daemon_camera => 'Caméra';

  @override
  String get startup_daemon_camera_desc => 'Vue en direct et enregistrement';

  @override
  String get startup_daemon_sentry => 'Mode Sentinelle';

  @override
  String get startup_daemon_sentry_desc => 'Détection de mouvement et alertes';

  @override
  String get startup_daemon_parking => 'Garde stationnement';

  @override
  String get startup_daemon_parking_desc =>
      'Surveille pendant le stationnement';

  @override
  String get startup_status_waiting => 'En attente';

  @override
  String get startup_status_starting => 'Démarrage';

  @override
  String get startup_status_ready => 'Prêt';

  @override
  String get startup_status_failed => 'Échec';

  @override
  String get startup_continue_anyway => 'Continuer quand même';

  @override
  String get startup_continue => 'Continuer →';

  @override
  String get live_retry => 'Réessayer';

  @override
  String get live_connecting => 'Connexion à la caméra…';

  @override
  String live_error_fmt(Object arg1) {
    return 'Erreur : $arg1';
  }

  @override
  String live_camera_unavailable_fmt(Object arg1) {
    return 'Caméra indisponible\n$arg1';
  }

  @override
  String get live_direction_all => 'Toutes';

  @override
  String get live_direction_front => 'Avant';

  @override
  String get live_direction_right => 'Droite';

  @override
  String get live_direction_rear => 'Arrière';

  @override
  String get live_direction_left => 'Gauche';

  @override
  String get trip_no_route_data => 'Aucune donnée d\'itinéraire pour ce trajet';

  @override
  String get trips_tab_trips => 'Trajets';

  @override
  String get trips_tab_stats => 'Statistiques';

  @override
  String get trips_tab_storage => 'Stockage';

  @override
  String get trips_filter_7_days => '7 jours';

  @override
  String get trips_filter_14_days => '14 jours';

  @override
  String get trips_filter_30_days => '30 jours';

  @override
  String trips_load_error(Object message) {
    return 'Erreur : $message';
  }

  @override
  String get trips_empty_state => 'Aucun trajet enregistré pour l\'instant';

  @override
  String get trips_period_summary_title => 'Résumé de la période';

  @override
  String get trips_stat_trips => 'Trajets';

  @override
  String get trips_stat_hours => 'Heures';

  @override
  String get trips_stat_efficiency => 'Efficacité';

  @override
  String get trips_stat_kwh => 'kWh';

  @override
  String get trips_stat_kwh_per_100km => 'kWh/100km';

  @override
  String trips_score_label(Object score) {
    return 'Score : $score';
  }

  @override
  String get trips_driver_score_title => 'Score du conducteur';

  @override
  String trips_driver_score_overall(Object score) {
    return 'Global : $score / 100';
  }

  @override
  String get trips_range_title => 'Autonomie personnalisée';

  @override
  String trips_range_byd_estimate(Object km) {
    return 'Estimation BYD : $km';
  }

  @override
  String trips_range_fuel(Object km) {
    return 'Autonomie carburant : $km';
  }

  @override
  String get trips_range_no_data => 'Pas encore assez de données';

  @override
  String get trips_dna_title => 'ADN de conduite';

  @override
  String get trips_dna_anticipation => 'Anticipation';

  @override
  String get trips_dna_smoothness => 'Souplesse';

  @override
  String get trips_dna_speed_discipline => 'Respect des vitesses';

  @override
  String get trips_dna_efficiency => 'Efficacité';

  @override
  String get trips_dna_consistency => 'Régularité';

  @override
  String get trips_storage_title => 'Stockage des trajets';

  @override
  String get trips_storage_analytics_label => 'Analyse des trajets';

  @override
  String get trips_storage_rate_label => 'Tarif de l’électricité';

  @override
  String get trips_storage_fuel_price_label => 'Prix du carburant (par litre)';

  @override
  String get trips_storage_tank_capacity_label =>
      'Capacité du réservoir (litres)';

  @override
  String get trips_storage_distance_unit_label => 'Unité de distance';

  @override
  String get trips_storage_efficiency_unit_label =>
      'Unité de consommation électrique';

  @override
  String get trips_storage_fuel_efficiency_unit_label =>
      'Unité de consommation de carburant';

  @override
  String get trips_storage_location_label => 'Emplacement de stockage';

  @override
  String get trips_storage_internal => 'Interne';

  @override
  String get trips_storage_sd_card => 'Carte SD';

  @override
  String get trips_storage_sd_card_unavailable => 'Carte SD (N/D)';

  @override
  String get trips_storage_apply => 'Appliquer les modifications';

  @override
  String trips_storage_usage_line(
    Object used,
    Object unit,
    Object limit,
    Object count,
  ) {
    return '$used $unit utilisés / limite $limit Mo · $count trajets';
  }

  @override
  String get trips_sync_title => 'Catalogue de la base de données';

  @override
  String get trips_sync_description =>
      'Réconcilie l’index des trajets avec les fichiers de télémétrie sur le disque.';

  @override
  String get trips_sync_button => 'Synchroniser la base';

  @override
  String get trips_sync_running => 'Synchronisation…';

  @override
  String trips_sync_success(Object added, Object removed, Object total) {
    return 'Synchronisation réussie : +$added -$removed ($total au total)';
  }

  @override
  String get trips_sync_failed_generic => 'Échec de la synchronisation';

  @override
  String get trips_detail_summary_title => 'Résumé du trajet';

  @override
  String get trips_detail_distance => 'Distance';

  @override
  String get trips_detail_duration => 'Durée';

  @override
  String get trips_detail_energy => 'Énergie';

  @override
  String get trips_detail_avg_speed => 'Vitesse moy.';

  @override
  String get trips_detail_max_speed => 'Vitesse max.';

  @override
  String get trips_detail_soc => 'Charge';

  @override
  String get trips_detail_cost => 'Coût';

  @override
  String get trips_detail_ext_temp => 'Temp. ext.';

  @override
  String get trips_detail_fuel_used => 'Carburant';

  @override
  String get trips_detail_fuel_cost => 'Coût carburant';

  @override
  String get trips_detail_electric_cost => 'Coût électrique';

  @override
  String get trips_detail_elev_gain => 'Dénivelé +';

  @override
  String get trips_detail_scores_title => 'Scores de conduite';

  @override
  String get trips_detail_unavailable => 'Détails du trajet indisponibles';

  @override
  String get trips_detail_loading => 'Chargement du trajet…';

  @override
  String trips_detail_route_points(Object count) {
    return '$count points GPS enregistrés';
  }

  @override
  String get rec_severity_critical => 'CRITIQUE';

  @override
  String get rec_severity_alert => 'ALERTE';

  @override
  String get location_loading_title => 'Chargement de la carte';

  @override
  String get location_permission_missing_title =>
      'Autorisation de localisation requise';

  @override
  String get location_permission_denied_title => 'Autorisation refusée';

  @override
  String get location_provider_disabled_title => 'GPS désactivé';

  @override
  String get location_waiting_for_fix_title => 'En attente du signal GPS';

  @override
  String get location_car_location_title => 'Position du véhicule';

  @override
  String get location_stale_title => 'Position obsolète';

  @override
  String get location_tile_failure_title => 'Carte indisponible';

  @override
  String get location_tile_failure_subtitle => 'Réseau indisponible';

  @override
  String get location_error_title => 'Erreur de localisation';

  @override
  String get location_action_grant => 'Autoriser';

  @override
  String get location_action_retry => 'Réessayer';

  @override
  String get location_mode_auto => 'Automatique';

  @override
  String get location_mode_light => 'Clair';

  @override
  String get location_mode_dark => 'Sombre';

  @override
  String get cd_recenter_on_car => 'Recentrer sur le véhicule';

  @override
  String get recording_lib_no_recordings_normal =>
      'Aucun enregistrement normal';

  @override
  String get recording_lib_no_recordings_sentry =>
      'Aucun événement de surveillance';

  @override
  String get recording_lib_no_recordings_proximity =>
      'Aucun événement de proximité';

  @override
  String recording_lib_camera_badge(Object arg1) {
    return 'C$arg1';
  }

  @override
  String get video_player_legend_person => 'personne';

  @override
  String get video_player_legend_car => 'voiture';

  @override
  String get video_player_legend_bike => 'vélo';

  @override
  String get video_player_legend_motion => 'mouvement';

  @override
  String get recording_lib_proximity_very_close => 'très proche';

  @override
  String get recording_lib_proximity_close => 'proche';

  @override
  String get recording_lib_proximity_mid => 'moyen';

  @override
  String get recording_lib_proximity_far => 'loin';

  @override
  String get surveillance_tab_general => 'Général';

  @override
  String get surveillance_tab_detection => 'Détection';

  @override
  String get surveillance_tab_recording => 'Enregistrement';

  @override
  String get surveillance_tab_storage => 'Stockage';

  @override
  String get surveillance_tab_advanced => 'Avancé';

  @override
  String get surveillance_general_title => 'Mode surveillance';

  @override
  String get surveillance_general_enable => 'Activer la surveillance';

  @override
  String get surveillance_general_status => 'État';

  @override
  String get surveillance_general_status_running => 'En cours';

  @override
  String get surveillance_general_status_idle => 'Inactif';

  @override
  String get surveillance_general_events_today => 'Événements aujourd\'hui';

  @override
  String get surveillance_safe_locations_title => 'Lieux sûrs';

  @override
  String get surveillance_safe_locations_subtitle =>
      'La caméra ne démarre pas si vous stationnez ici';

  @override
  String get surveillance_safe_locations_enable => 'Désactiver aux lieux sûrs';

  @override
  String get surveillance_safe_locations_empty =>
      'Aucun lieu sûr ajouté pour le moment';

  @override
  String get surveillance_safe_locations_add_current =>
      'Ajouter la position actuelle comme zone sûre';

  @override
  String get surveillance_safe_locations_no_gps => 'Position GPS indisponible';

  @override
  String surveillance_safe_locations_zone_label(Object arg1, Object arg2) {
    return '$arg1  (${arg2}m)';
  }

  @override
  String get surveillance_detection_title => 'Paramètres de détection';

  @override
  String get surveillance_detection_preset_label => 'Profil d\'environnement';

  @override
  String get surveillance_preset_outdoor => 'Extérieur';

  @override
  String get surveillance_preset_garage => 'Garage';

  @override
  String get surveillance_preset_street => 'Rue';

  @override
  String get surveillance_preset_custom => 'Personnalisé';

  @override
  String surveillance_detection_sensitivity_label(Object arg1) {
    return 'Sensibilité (1=stricte, 5=sensible) : $arg1';
  }

  @override
  String get surveillance_detection_objects_label => 'Détecter les objets';

  @override
  String get surveillance_detection_object_person => 'personne';

  @override
  String get surveillance_detection_object_car => 'voiture';

  @override
  String get surveillance_detection_object_bike => 'vélo';

  @override
  String get surveillance_recording_title => 'Enregistrement d\'événements';

  @override
  String surveillance_recording_pre_label(Object arg1) {
    return 'Pré-enregistrement (secondes avant l\'événement) : $arg1';
  }

  @override
  String surveillance_recording_post_label(Object arg1) {
    return 'Post-enregistrement (secondes après l\'événement) : $arg1';
  }

  @override
  String surveillance_seconds_value(Object arg1) {
    return '${arg1}s';
  }

  @override
  String get surveillance_storage_title => 'Stockage de surveillance';

  @override
  String get surveillance_storage_location_label => 'Emplacement de stockage';

  @override
  String get surveillance_storage_internal => 'Interne';

  @override
  String get surveillance_storage_sd_card => 'Carte SD';

  @override
  String get surveillance_storage_sd_card_na => 'Carte SD (N/D)';

  @override
  String get surveillance_storage_limit_label =>
      'Limite de stockage — supprime les plus anciens automatiquement';

  @override
  String get surveillance_storage_usage_label => 'Utilisation du stockage';

  @override
  String get surveillance_storage_files_label => 'Fichiers';

  @override
  String surveillance_storage_usage(Object arg1, Object arg2) {
    return '$arg1 utilisés / limite $arg2';
  }

  @override
  String surveillance_storage_files(num arg1) {
    String _temp0 = intl.Intl.pluralLogic(
      arg1,
      locale: localeName,
      other: '$arg1 événements',
      one: '$arg1 événement',
    );
    return '$_temp0';
  }

  @override
  String get surveillance_storage_path_label => 'Chemin';

  @override
  String get surveillance_format_title => 'Formater le lecteur externe';

  @override
  String get surveillance_format_warning =>
      'Efface définitivement TOUTES les données de la carte SD ou clé USB.';

  @override
  String get surveillance_format_button => 'Formater carte SD/USB';

  @override
  String get surveillance_format_confirm =>
      'Appuyez à nouveau — TOUTES les données seront EFFACÉES';

  @override
  String get surveillance_format_running =>
      'Formatage en cours… veuillez patienter';

  @override
  String get surveillance_dismiss => 'Ignorer';

  @override
  String get surveillance_sync_title => 'Catalogue de la base de données';

  @override
  String get surveillance_sync_description =>
      'Réconcilie l\'index de surveillance avec les fichiers sur le disque.';

  @override
  String get surveillance_sync_button => 'Synchroniser la base de données';

  @override
  String get surveillance_sync_running => 'Synchronisation…';

  @override
  String get surveillance_advanced_camera_title => 'Sélection des caméras';

  @override
  String get surveillance_advanced_camera_front => 'Avant';

  @override
  String get surveillance_advanced_camera_right => 'Droite';

  @override
  String get surveillance_advanced_camera_rear => 'Arrière';

  @override
  String get surveillance_advanced_camera_left => 'Gauche';

  @override
  String get surveillance_advanced_ai_title => 'IA et dissuasion';

  @override
  String get surveillance_advanced_ai_detection => 'Détection par IA';

  @override
  String get surveillance_advanced_night_mode => 'Mode nuit';

  @override
  String get surveillance_advanced_deterrent_label => 'Action dissuasive';

  @override
  String get surveillance_deterrent_silent => 'Silencieux';

  @override
  String get surveillance_deterrent_horn => 'Klaxon';

  @override
  String get surveillance_deterrent_flash => 'Appel de phares';

  @override
  String get surveillance_apply_button => 'Appliquer les modifications';

  @override
  String get surveillance_apply_failed => 'Échec de l\'enregistrement';

  @override
  String get surveillance_general_battery_warning =>
      'Le mode sentinelle consomme de l\'énergie supplémentaire de la batterie 12V tant qu\'il est actif.';

  @override
  String get surveillance_general_camera_contention_warning =>
      'Une autre application utilise actuellement la caméra.';

  @override
  String get pairing_title => 'Associer un appareil';

  @override
  String get pairing_scan_hint =>
      'Scannez avec l\'application BladeWatch sur votre téléphone. Le code ne fonctionne qu\'une fois.';

  @override
  String pairing_expires_in(String time) {
    return 'Expire dans $time';
  }

  @override
  String get pairing_expired => 'Ce code a expiré.';

  @override
  String get pairing_new_code => 'Nouveau code';

  @override
  String get pairing_remote_note =>
      'L\'association active l\'accès à distance pour ce véhicule.';

  @override
  String get pairing_lan_title => 'Connexion directe sur ce Wi-Fi';

  @override
  String get pairing_lan_body =>
      'Un appareil associé sur le même Wi-Fi que le véhicule s\'y connecte directement et de façon chiffrée, sans passer par Internet. Désactivé tant que vous ne l\'activez pas.';

  @override
  String get pairing_devices_title => 'Appareils associés';

  @override
  String get pairing_devices_empty => 'Aucun appareil associé pour l\'instant.';

  @override
  String get pairing_remove => 'Retirer';

  @override
  String pairing_remove_confirm_title(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get pairing_remove_confirm_body =>
      'Il perd l\'accès immédiatement. Vos autres appareils continuent de fonctionner.';

  @override
  String get pairing_error => 'Le service caméra n\'a pas répondu. Réessayez.';

  @override
  String get pairing_wifi_hint =>
      'Téléviseur ou ordinateur ? Choisissez « Associer par Wi-Fi » dans son app BladeWatch. La connexion directe doit être activée.';

  @override
  String pairing_wifi_title(String name) {
    return 'Associer $name ?';
  }

  @override
  String get pairing_wifi_body =>
      'N\'associez que s\'il affiche ce même nombre.';

  @override
  String get pairing_wifi_accept => 'Associer';

  @override
  String get pairing_wifi_refuse => 'Ne pas associer';

  @override
  String get daemon_name_pear => 'Accès à distance (Pear)';

  @override
  String get pear_status_reachable => 'Accessible de partout';

  @override
  String get pear_status_unreachable =>
      'Inaccessible : pas de connexion au réseau Pear';

  @override
  String get pear_status_unknown => 'Accessibilité inconnue';

  @override
  String pear_devices_connected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appareils connectés',
      one: '$count appareil connecté',
      zero: 'Aucun appareil connecté',
    );
    return '$_temp0';
  }

  @override
  String pear_last_connection(String time) {
    return 'Dernière connexion : $time';
  }

  @override
  String get pear_tile_off => 'Désactivé';

  @override
  String get trips_cost_total => 'Coût total';

  @override
  String get trips_cost_no_rate =>
      'Définissez un tarif d\'électricité dans les réglages des trajets pour voir les coûts.';

  @override
  String get trips_cost_mixed_currency =>
      'Les trajets sont chiffrés dans plusieurs devises, aucun total n\'est donc affiché.';

  @override
  String dashboard_chip_gear(String gear) {
    return 'Rapport $gear';
  }

  @override
  String dashboard_chip_drive_mode(String mode) {
    return 'Mode : $mode';
  }

  @override
  String dashboard_chip_auto_hold(String state) {
    return 'Auto Hold : $state';
  }

  @override
  String get auto_hold_disabled => 'Désactivé';

  @override
  String get auto_hold_enabled => 'Activé';

  @override
  String get auto_hold_active => 'Maintien';

  @override
  String get dashboard_hud_overview => 'Aperçu';

  @override
  String get dashboard_hud_telemetry => 'Télémétrie';

  @override
  String get dashboard_hud_link_active => 'SECURE_LINK: ACTIVE';

  @override
  String get dashboard_hud_link_offline => 'SECURE_LINK: OFFLINE';

  @override
  String get settings_section_relay => 'Accès par relais';

  @override
  String get settings_relay_subtitle =>
      'Joignez la voiture en données mobiles lorsqu\'elle est connectée via sa carte SIM.';

  @override
  String get settings_relay_use_title => 'Utiliser mon relais';

  @override
  String get settings_relay_use_subtitle =>
      'Uniquement pour un relais que vous gérez vous-même, avec la même clé à 12 chiffres sur le relais et sur chaque téléphone.';

  @override
  String get settings_relay_key_label => 'Clé du relais';

  @override
  String get settings_relay_key_invalid =>
      'Saisissez la clé du relais à 12 chiffres.';

  @override
  String get settings_relay_key_needed =>
      'Saisissez votre clé du relais pour commencer à l\'utiliser.';

  @override
  String get settings_relay_save => 'Enregistrer';

  @override
  String get settings_relay_change => 'Modifier';

  @override
  String get settings_relay_remove => 'Supprimer la clé';

  @override
  String get settings_relay_save_failed =>
      'Échec de l\'enregistrement. Réessayez.';

  @override
  String get settings_relay_explainer =>
      'Le téléphone et la voiture se connectent directement dès que possible. Le relais n\'est utilisé que lorsque les deux sont sur des réseaux mobiles qui l\'empêchent, et il ne peut pas lire ce qu\'il transmet.';

  @override
  String get settings_section_security => 'Sécurité';

  @override
  String get settings_section_security_subtitle =>
      'Exiger un code PIN pour ouvrir Paramètres et Surveillance.';

  @override
  String get settings_lock_switch_label => 'Code PIN des paramètres';

  @override
  String get settings_lock_change_pin => 'Changer le code PIN';

  @override
  String get settings_lock_enter_title => 'Saisir le code PIN';

  @override
  String get settings_lock_enter_subtitle =>
      'Saisissez votre code PIN à 6 chiffres';

  @override
  String get settings_lock_new_pin_title => 'Définir un nouveau code PIN';

  @override
  String get settings_lock_confirm_pin_title =>
      'Confirmez votre nouveau code PIN';

  @override
  String get settings_lock_mismatch =>
      'Les codes PIN ne correspondent pas. Réessayez.';

  @override
  String settings_lock_wrong_pin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Code PIN incorrect. Il reste $count tentatives.',
      one: 'Code PIN incorrect. Il reste $count tentative.',
    );
    return '$_temp0';
  }

  @override
  String settings_lock_locked_out(String time) {
    return 'Trop de tentatives. Réessayez dans $time.';
  }

  @override
  String get settings_lock_unreachable =>
      'Impossible de contacter le service BladeWatch pour le moment.';

  @override
  String get settings_lock_disable_confirm_title =>
      'Désactiver le code PIN des paramètres ?';

  @override
  String get settings_lock_disable_confirm_body =>
      'Les paramètres s\'ouvriront sans code PIN jusqu\'à ce que vous le réactiviez.';

  @override
  String get settings_lock_turn_off => 'Désactiver';

  @override
  String get settings_lock_explainer =>
      'Ce code PIN est partagé avec chaque appareil compagnon associé. Un appareil compagnon avec empreinte digitale ou reconnaissance faciale peut le réinitialiser si vous l\'oubliez.';

  @override
  String get settings_lock_backspace => 'Supprimer le dernier chiffre';

  @override
  String get settings_lock_save_failed =>
      'Impossible d\'enregistrer. Réessayez.';

  @override
  String get dashboard_trip_start => 'Démarrer le trajet';

  @override
  String get dashboard_trip_stop => 'Arrêter le trajet';

  @override
  String dashboard_trip_manual_running(String elapsed, String distance) {
    return 'Trajet manuel en cours · $elapsed · $distance';
  }

  @override
  String get dashboard_trip_auto_running_hint =>
      'Trajet automatique en cours. Démarrer un trajet manuel le termine et en commence un nouveau.';

  @override
  String get dashboard_trip_error =>
      'Impossible de joindre la voiture. Réessayez.';

  @override
  String get trip_reminder_title => 'Trajet toujours en cours d’enregistrement';

  @override
  String trip_reminder_body_acc_off(String elapsed) {
    return 'Vous avez éteint la voiture pendant l’enregistrement de votre trajet manuel ($elapsed jusqu’ici).';
  }

  @override
  String trip_reminder_body_parked(String elapsed) {
    return 'La voiture est à l’arrêt depuis 30 minutes pendant l’enregistrement de votre trajet manuel ($elapsed jusqu’ici).';
  }

  @override
  String get trip_reminder_keep => 'Continuer l’enregistrement';

  @override
  String get trip_reminder_stop => 'Arrêter le trajet';

  @override
  String get trips_manual_badge => 'Manuel';

  @override
  String get trips_detail_ev_title => 'Conduite électrique (EV)';

  @override
  String get trips_detail_hev_title => 'Conduite hybride (HEV)';

  @override
  String get trips_detail_kwh_per_100km => 'kWh / 100 km';

  @override
  String get trips_detail_kwh_per_100mi => 'kWh / 100 mi';

  @override
  String get trips_detail_l_per_100km => 'L / 100 km';

  @override
  String get trips_detail_l_per_100mi => 'L / 100 mi';

  @override
  String dashboard_trip_live_cost(String electric, String fuel, String total) {
    return 'Jusqu’ici : électricité $electric · carburant $fuel · total $total';
  }

  @override
  String dashboard_trip_live_cost_ev(String electric) {
    return 'Jusqu’ici : électricité $electric';
  }

  @override
  String get settings_section_share => 'Partage de trajet';

  @override
  String get settings_share_subtitle =>
      'Partagez la position en direct d\'un trajet via votre propre serveur';

  @override
  String get share_intro =>
      'Associez la voiture à votre propre serveur de partage BladeWatch. Ensuite, pendant un trajet manuel, « Partager la position » sur le tableau de bord donne un lien vers la position en direct et le parcours depuis le départ.';

  @override
  String get share_server_url => 'Adresse du serveur';

  @override
  String get share_code => 'Code d’association';

  @override
  String get share_pair => 'Associer';

  @override
  String share_paired_to(String url) {
    return 'Associé à $url';
  }

  @override
  String get share_unpair => 'Dissocier';

  @override
  String share_unpair_confirm(String url) {
    return 'Dissocier la voiture de $url ? Un partage en cours s’arrête.';
  }

  @override
  String get share_err_invalid_code =>
      'Code incorrect, déjà utilisé ou expiré : créez-en un nouveau sur la page d’administration.';

  @override
  String get share_err_insecure_url => 'L’adresse doit commencer par https://';

  @override
  String get share_err_bad_url =>
      'Saisissez seulement l’adresse du serveur, par exemple https://share.example.com';

  @override
  String get share_err_unreachable => 'Le serveur est injoignable.';

  @override
  String get share_err_server => 'Le serveur a refusé la demande.';

  @override
  String get share_err_unauthorized =>
      'Le serveur n’accepte plus cette voiture : associez-la de nouveau.';

  @override
  String get share_err_not_paired =>
      'Associez d’abord la voiture à votre serveur : Réglages > Partage de trajet.';

  @override
  String get share_err_no_trip => 'Démarrez d’abord un trajet.';

  @override
  String get dashboard_share_location => 'Partager la position';

  @override
  String get dashboard_sharing_location => 'Position partagée : voir le lien';

  @override
  String get share_dialog_title => 'Lien de position en direct';

  @override
  String get share_dialog_privacy =>
      'Toute personne ayant ce lien voit la position de la voiture en direct jusqu’à l’arrêt du partage ou la fin du trajet.';

  @override
  String get share_stop => 'Arrêter le partage';

  @override
  String get share_copy => 'Copier le lien';

  @override
  String get share_copied => 'Lien copié';

  @override
  String get share_sync_now => 'Synchroniser maintenant';

  @override
  String get share_synced => 'Données de position envoyées';

  @override
  String get trips_delete_tooltip => 'Supprimer le trajet';

  @override
  String get trips_delete_confirm =>
      'Supprimer ce trajet ? Son parcours et ses statistiques sont effacés de la voiture. Action irréversible.';

  @override
  String get trips_delete_failed => 'Impossible de supprimer le trajet';
}
