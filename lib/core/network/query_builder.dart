/// Backend uses Mongo-style `apiFeatures`: `?limit=10&page=1&searchBy=...&sort=...&where[field]=value&populate=...`.
class Q {
  Q();

  final Map<String, dynamic> _q = {};

  Q limit(int v) {
    _q['limit'] = v;
    return this;
  }

  Q page(int v) {
    _q['page'] = v;
    return this;
  }

  Q sort(String v) {
    _q['sort'] = v;
    return this;
  }

  Q searchBy(String v) {
    _q['searchBy'] = v;
    return this;
  }

  Q populate(String v) {
    _q['populate'] = v;
    return this;
  }

  Q where(String key, Object value) {
    _q['where[$key]'] = value;
    return this;
  }

  Q filter(String key, Object value) {
    _q[key] = value;
    return this;
  }

  Map<String, dynamic> build() => Map.unmodifiable(_q);
}
