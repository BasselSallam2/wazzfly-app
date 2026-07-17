/// Same rules as [MongoDB ObjectId](https://www.mongodb.com/docs/manual/reference/method/ObjectId/): 24 hex chars.
bool isValidMongoObjectId(String? s) {
  if (s == null || s.isEmpty) return false;
  return RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(s.trim());
}
