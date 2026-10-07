namespace Files {
    array<Map@> GetMapsFromList(const string &in path) {
        _Logging::Trace("[GetMapsFromList] Getting maps from path \"" + path + "\".");

        if (!IO::FileExists(path)) {
            _Logging::Warn("[GetMapsFromList] Failed to find file in provided path. Make sure to use an absolute path!", true);
            return {};
        }

        if (!path.ToLower().EndsWith(".txt") && !path.ToLower().EndsWith(".json")) {
            _Logging::Warn("[GetMapsFromList] The path \"" + path + "\" doesn't correspond to a JSON or text file!", true);
            return {};
        }

        array<string> lines;

        if (path.ToLower().EndsWith(".txt")) {
            lines = GetListFromText(path);
        } else {
            lines = GetListFromJson(path);
        }

        if (lines.IsEmpty()) {
            _Logging::Warn("[GetMapsFromList] List file is empty!", true);
            return {};
        }

        array<int> tmxIds;
        array<string> uuids;

        for (uint i = 0; i < lines.Length; i++) {
            if (TMX::IsMapId(lines[i])) {
                tmxIds.InsertLast(Text::ParseUInt(lines[i]));
            } else if (TM::IsMapUid(lines[i])) {
                uuids.InsertLast(lines[i]);
            } else {
                _Logging::Warn("[GetMapsFromList] Unknown map identifier \"" + lines[i] + "\" found when parsing map list, ignoring...");
            }
        }

        if (!uuids.IsEmpty() && !tmxIds.IsEmpty()) {
            _Logging::Warn("[GetMapsFromList] List contains both UIDs and TMX IDs, order might not be respected!", true);
        }

        array<Map@> maps;

        if (!uuids.IsEmpty()) {
            maps = TM::GetMultipleMapsFromUids(uuids);
        }

        if (!tmxIds.IsEmpty()) {
            array<TMX::MapInfo@> tmxMaps = TMX::GetMultipleMapsFromIds(tmxIds);

            for (uint i = 0; i < tmxMaps.Length; i++) {
                maps.InsertLast(Map(tmxMaps[i]));
            }
        }

        _Logging::Trace("[GetMapsFromList] Found " + maps.Length + " maps from " + lines.Length + " lines in list file.");

        return maps;
    }

    array<string> GetListFromText(const string &in path) {
        if (!IO::FileExists(path)) {
            _Logging::Error("[GetListFromText] Failed to find file in path \"" + path + "\"", true);
            return {};
        }

        if (!path.ToLower().EndsWith(".txt")) {
            _Logging::Error("[GetListFromText] Path doesn't correspond to a text file.", true);
            return {};
        }

        IO::File f(path, IO::FileMode::Read);

        array<string> lines;

        while (!f.EOF()) {
            string line = f.ReadLine().Trim();

            if (line == "") {
                continue;
            }

            // List should be a value per line, but in case the user used a single line
            array<string> values = line.Split(",");

            for (uint i = 0; i < values.Length; i++) {
                string value = values[i].Trim().Replace(",", "").Replace("\"", "");

                if (value != "") {
                    lines.InsertLast(value);
                }
            }
        }

        f.Close();

        return lines;
    }

    array<string> GetListFromJson(const string &in path) {
        if (!IO::FileExists(path)) {
            _Logging::Error("[GetListFromJson] Failed to find file in path \"" + path + "\"", true);
            return {};
        }

        if (!path.ToLower().EndsWith(".json")) {
            _Logging::Error("[GetListFromJson] Path doesn't correspond to a JSON file.", true);
            return {};
        }

        Json::Value@ json = Json::FromFile(path);

        if (json.GetType() != Json::Type::Array) {
            _Logging::Warn("[GetListFromJson] Invalid JSON type for map list!", true);
            return {};
        }

        array<string> lines;

        for (uint i = 0; i < json.Length; i++) {
            switch (json[i].GetType()) {
                case Json::Type::String:
                    lines.InsertLast(json[i]);
                    break;
                case Json::Type::Number:
                    lines.InsertLast(tostring(int(json[i])));
                    break;
                default:
                    _Logging::Warn("[GetListFromJson] Invalid line in JSON object. Ignoring...");
                    break;
            }
        }

        return lines;
    }
}
