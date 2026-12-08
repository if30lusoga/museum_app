import 'package:flutter/foundation.dart';
import '../models.dart';
import '../services/artic_service.dart';

class GalleryVM extends ChangeNotifier {
  final ArticService _service;
  GalleryVM(this._service);

  bool _busy = false;
  bool get busy => _busy;

  String? _error;
  String? get error => _error;

  Room? _room;
  Room? get room => _room;

  List<Artwork> _artworks = const [];
  List<Artwork> get artworks => _artworks;

  bool get isEmpty =>
      !_busy && _error == null && _room != null && _artworks.isEmpty;

  // replaced (never edited in place) so the view cannot change it
  Set<int> _savedIds = const {};
  Set<int> get savedIds => _savedIds;

  bool isSaved(int id) => _savedIds.contains(id);

  void toggleSaved(Artwork artwork) {
    final updated = Set<int>.from(_savedIds);
    if (!updated.remove(artwork.id)) updated.add(artwork.id);
    _savedIds = Set.unmodifiable(updated);
    notifyListeners();
  }

  // ignores a slow response if the person already picked another room
  int _requestId = 0;

  Future<void> loadRoom(Room room) async {
    final requestId = ++_requestId;
    _room = room;
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.searchArtworks(room.query);
      if (requestId != _requestId) return;
      _artworks = List.unmodifiable(result);
      //_artworks = const [];
    } catch (e) {
      if (requestId != _requestId) return;
      debugPrint('loadRoom error: $e');
      _artworks = const [];
      _error = 'Could not load this room. Check your connection and try again.';
    } finally {
      if (requestId == _requestId) {
        _busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> retry() async {
    final current = _room;
    if (current != null) await loadRoom(current);
  }
}
