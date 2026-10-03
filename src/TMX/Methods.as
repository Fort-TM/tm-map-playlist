namespace TMX {
	bool IsMapId(const string &in id) {
		return Regex::IsMatch(id, "^\\d{1,6}$");
	}
}
