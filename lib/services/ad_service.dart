import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../utils/app_http.dart' as http;
import '../models/ad_model.dart';

class AdService {
  static const String _apiUrl = 'https://api-africa.vie-ecoles.com/api/africa/publicites-list';

  // Cache de session partagé par toutes les instances : la liste complète est
  // chargée une fois (l'accueil la précharge via la bannière), puis filtrée
  // localement — sinon chaque écran (dont les lecteurs vidéo, qui attendent
  // les pubs avant de démarrer) refaisait le même appel réseau.
  static const Duration _cacheTtl = Duration(minutes: 10);
  static Future<List<AdModel>>? _inFlight;
  static List<AdModel>? _cachedAds;
  static DateTime? _cachedAt;

  Future<List<AdModel>> fetchAds({String? format, String? page}) async {
    final all = await _fetchAllActiveAds();
    var ads = all;
    if (format != null && format.trim().isNotEmpty) {
      final targetFormat = format.trim().toLowerCase();
      ads = ads.where((ad) => ad.format.trim().toLowerCase() == targetFormat).toList();
    }
    if (page != null && page.trim().isNotEmpty) {
      final targetPage = page.trim().toLowerCase();
      ads = ads.where((ad) => ad.page.trim().toLowerCase() == targetPage).toList();
    }
    return ads;
  }

  Future<List<AdModel>> _fetchAllActiveAds() {
    final cachedAt = _cachedAt;
    if (_cachedAds != null && cachedAt != null && DateTime.now().difference(cachedAt) < _cacheTtl) {
      return Future.value(_cachedAds);
    }
    return _inFlight ??= _loadFromNetwork().whenComplete(() => _inFlight = null);
  }

  Future<List<AdModel>> _loadFromNetwork() async {
    final Stopwatch stopwatch = Stopwatch()..start();
    debugPrint('📢 [AdService] Appel API publicités: $_apiUrl');
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      stopwatch.stop();

      debugPrint('📡 [AdService] Statut HTTP: ${response.statusCode} (${stopwatch.elapsedMilliseconds} ms)');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        debugPrint('📋 [AdService] ${jsonList.length} publicité(s) reçue(s) de l\'API');
        
        List<AdModel> allAds = jsonList.map((json) => AdModel.fromJson(json)).toList();
        
        final activeAds = allAds.where((ad) => ad.isActive).toList();
        _cachedAds = activeAds;
        _cachedAt = DateTime.now();

        debugPrint('✅ [AdService] ${activeAds.length} publicité(s) active(s) mise(s) en cache');
        return activeAds;
      } else {
        debugPrint('❌ [AdService] Échec du chargement des pubs (Status code: ${response.statusCode}, Body: ${response.body})');
        throw Exception('Failed to load ads (Status code: ${response.statusCode})');
      }
    } catch (e, stackTrace) {
      if (stopwatch.isRunning) stopwatch.stop();
      debugPrint('❌ [AdService] Erreur lors de la récupération des publicités: $e');
      debugPrint('🔍 [AdService] StackTrace: $stackTrace');
      return [];
    }
  }
}
