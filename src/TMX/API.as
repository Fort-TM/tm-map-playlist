namespace TMX {
    array<TMX::Tag@> AllTags;

    TMX::MapInfo@ GetMap(int mapId) {
        string reqUrl = "https://trackmania.exchange/api/maps?count=1000&fields=" + MAP_FIELDS + "&id=" + mapId;

        _Logging::Trace("[GetMap] Fetching TMX map with ID #" + mapId);

        try {
            Json::Value json = API::GetAsync(reqUrl);

            _Logging::Debug("[GetMap] JSON:" + Json::Write(json));

            if (json.GetType() == Json::Type::Null || !json.HasKey("Results")) {
                _Logging::Error("[GetMap] Something went wrong while fetching map with ID #" + mapId, true);
                return null;
            }

            if (json["Results"].Length == 0) {
                _Logging::Error("[GetMap] Failed to find a map with ID #" + mapId + ". Map might be private or deleted.", true);
                return null;
            }

            return TMX::MapInfo(json["Results"][0]);
        } catch {
            _Logging::Error("[GetMap] An error occurred while fetching map with ID #" + mapId + " from TMX: " + getExceptionInfo(), true);
            return null;
        }
    }

    array<TMX::MapInfo@> GetMultipleMapsFromIds(array<int> mapIds) {
        array<array<int>> idChunks = Chunks(mapIds, 75);
        array<TMX::MapInfo@> maps;

        for (uint c = 0; c < idChunks.Length; c++) {
            string idStr = "";

            for (uint i = 0; i < idChunks[c].Length; i++) {
                idStr += tostring(idChunks[c][i]);

                if (i < idChunks[c].Length - 1) {
                    idStr += ",";
                }
            }

            string reqUrl = "https://trackmania.exchange/api/maps?count=1000&fields=" + MAP_FIELDS + "&id=" + idStr;

            _Logging::Trace("[GetMultipleMapsFromIds] Fetching TMX maps with IDs " + idStr);

            try {
                Json::Value json = API::GetAsync(reqUrl);

                _Logging::Debug("[GetMultipleMapsFromIds] JSON:" + Json::Write(json));

                if (json.GetType() == Json::Type::Null || !json.HasKey("Results")) {
                    _Logging::Error("[GetMultipleMapsFromIds] Something went wrong while fetching multiple maps by ID", true);
                    return {};
                }

                if (json["Results"].Length == 0) {
                    _Logging::Error("[GetMap] Failed to find maps with IDs " + idStr + ". Make sure the maps are not private or deleted.", true);
                    return {};
                }

                for (uint i = 0; i < json["Results"].Length; i++) {
                    maps.InsertLast(TMX::MapInfo(json["Results"][i]));
                }
            } catch {
                _Logging::Error("[GetMultipleMapsFromIds] An error occurred while fetching maps with IDs " + idStr + " from TMX: " + getExceptionInfo(), true);
                return {};
            }

            if (c < idChunks.Length - 1) {
                sleep(1000);
            }
        }

        for (uint i = 0; i < maps.Length; i++) {
            maps[i].Position = mapIds.Find(maps[i].MapId);
        }

        // API doesn't return maps in order
        if (maps.Length > 1) {
            maps.Sort(function(a, b) {
                return a.Position < b.Position;
            });
        }

        if (maps.Length < mapIds.Length) {
            _Logging::Warn("[GetMultipleMapsFromIds] Found " + maps.Length + " maps from " + mapIds.Length + " IDs. Some maps might be private or deleted.");
        } else {
            _Logging::Trace("[GetMultipleMapsFromIds] Found " + maps.Length + " maps from " + mapIds.Length + " IDs.");
        }

        return maps;
    }

    TMX::MapInfo@ GetMapFromUid(const string &in mapUid) {
        string reqUrl = "https://trackmania.exchange/api/maps?count=1000&fields=" + MAP_FIELDS + "&uid=" + mapUid;

        _Logging::Trace("[GetMapFromUid] Fetching TMX map with UID " + mapUid);

        try {
            Json::Value json = API::GetAsync(reqUrl);

            _Logging::Debug("[GetMapFromUid] JSON:" + Json::Write(json));

            if (json.GetType() == Json::Type::Null || !json.HasKey("Results")) {
                _Logging::Error("[GetMapFromUid] Something went wrong while fetching map with UID " + mapUid, true);
                return null;
            }

            if (json["Results"].Length == 0) {
                _Logging::Error("[GetMapFromUid] Failed to find a map with UID " + mapUid + ". Map might be private or deleted.", true);
                return null;
            }

            return TMX::MapInfo(json["Results"][0]);
        } catch {
            _Logging::Error("[GetMapFromUid] An error occurred while fetching map with UID " + mapUid + " from TMX: " + getExceptionInfo(), true);
            return null;
        }
    }

    TMX::MappackInfo@ GetMappack(int mappackId) {
        string reqUrl = "https://trackmania.exchange/api/mappacks?fields=" + MAPPACK_FIELDS + "&id=" + mappackId;

        _Logging::Trace("[GetMappack] Fetching TMX mappack with ID #" + mappackId);

        try {
            Json::Value json = API::GetAsync(reqUrl);

            _Logging::Debug("[GetMappack] JSON:" + Json::Write(json));

            if (json.GetType() == Json::Type::Null || !json.HasKey("Results")) {
                _Logging::Error("[GetMappack] Something went wrong while fetching mappack with ID #" + mappackId);
                return null;
            }

            if (json["Results"].Length == 0) {
                _Logging::Error("[GetMappack] Failed to find a mappack with ID #" + mappackId + ". Mappack might not exist.", true);
                return null;
            }

            TMX::MappackInfo@ mappack = TMX::MappackInfo(json["Results"][0]);

            _Logging::Info("[GetMappack] Found mappack \"" + mappack.Name + "\" from ID #" + mappackId + ".");
            return mappack;
        } catch {
            _Logging::Error("[GetMappack] An error occurred while fetching mappack with ID #" + mappackId + ": " + getExceptionInfo(), true);
            return null;
        }
    }

    array<TMX::MapInfo@> GetMappackMaps(int mappackId) {
        array<TMX::MapInfo@> maps;
        bool moreMaps = true;
        int lastId = 0;

        _Logging::Trace("[GetMappackMaps] Getting maps from mappack ID " + mappackId);

        while (moreMaps) {
            string reqUrl = "https://trackmania.exchange/api/maps?count=1000&fields=" + MAP_FIELDS + "&mappackid=" + mappackId;
            if (moreMaps && lastId != 0) reqUrl += "&after=" + lastId;

            _Logging::Debug("[GetMappackMaps] Request URL: " + reqUrl);

            try {
                Json::Value json = API::GetAsync(reqUrl);

                _Logging::Debug("[GetMappackMaps] JSON: " + Json::Write(json));

                if (json.GetType() == Json::Type::Null || !json.HasKey("Results")) {
                    _Logging::Error("[GetMappackMaps] Something went wrong while fetching maps from mappack ID #" + mappackId, true);
                    return maps;
                }

                if (json["Results"].Length == 0) {
                    if (maps.IsEmpty()) {
                        _Logging::Error("[GetMappackMaps] Found 0 maps for mappack ID #" + mappackId + ". Mappack might not exist or is empty", true);
                    }

                    return maps;
                }

                Json::Value@ items = json["Results"];
                moreMaps = json["More"];

                for (uint i = 0; i < items.Length; i++) {
                    TMX::MapInfo@ info = TMX::MapInfo(items[i]);
                    maps.InsertLast(info);

                    if (moreMaps && i == items.Length - 1) {
                        lastId = info.MapId;
                    }
                }

                if (moreMaps) {
                    sleep(1000);
                }
            } catch {
                _Logging::Error("[GetMappackMaps] An error occurred while fetching the maps from mappack ID #" + mappackId + ": " + getExceptionInfo(), true);
                return {};
            }
        }

        _Logging::Info("[GetMappackMaps] Found " + maps.Length + " maps from mappack ID #" + mappackId);
        return maps;
    }

    void GetTags() {
        string reqUrl = "https://trackmania.exchange/api/meta/tags";

        _Logging::Trace("[GetTags] Getting tags from TMX.");

        try {
            Json::Value json = API::GetAsync(reqUrl);

            if (json.GetType() == Json::Type::Null) {
                _Logging::Error("[GetTags] Something went wrong while fetching the tags from TMX", true);
                return;
            }

            for (uint i = 0; i < json.Length; i++) {
                TMX::Tag@ tag = TMX::Tag(json[i]);
                AllTags.InsertLast(tag);
            }

            AllTags.Sort(function(a, b) { return a.Name < b.Name; });

            _Logging::Trace("[GetTags] Retrieved " + AllTags.Length + " tags from TMX.");
        } catch {
            _Logging::Error("[GetTags] An error occurred while fetching the tags from TMX: " + getExceptionInfo(), true);
        }
    }
}
