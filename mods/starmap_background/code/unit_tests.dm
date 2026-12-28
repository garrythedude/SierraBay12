// =================================================================
// STARMAP UNIT TESTS
// =================================================================

/datum/unit_test/starmap_systems
	name = "STARMAP: Homeworlds Shall Be In Systems That Are On The Map"

/datum/unit_test/starmap_systems/start_test()
	var/list/homeworlds = get_starmap_homeworlds()
	if(!length(homeworlds))
		fail("homeworlds.json is empty or is not valid JSON.")
		return 1

	var/list/system_ids = get_system_ids()
	if(!length(system_ids))
		fail("map/starmap_data.js has no systems or is not in the expected format.")
		return 1

	var/fails = 0
	for(var/system_id in homeworlds)
		if(!(system_id in system_ids))
			fails++
			log_bad("System '[system_id]' of homeworlds.json is not on the map.")

	if(fails)
		fail("[fails] system(s) of homeworlds.json are not on the map.")
	else
		pass("All [length(homeworlds)] systems of homeworlds.json are on the map.")
	return 1

// The map data is a script: plain JSON between "window.MAP_DATA = " and the last ";".
/datum/unit_test/starmap_systems/proc/get_system_ids()
	var/static/prefix = "window.MAP_DATA = "
	var/text = file2text('mods/starmap_background/map/starmap_data.js')
	if(findtext(text, prefix) != 1)
		return
	var/list/map_data
	try
		map_data = json_decode(copytext(text, length(prefix) + 1, findlasttext(text, ";")))
	catch(var/exception/e)
		log_bad("map/starmap_data.js is not valid JSON: [e]")
	if(!islist(map_data) || !islist(map_data["nodes"]))
		return
	. = list()
	for(var/list/node in map_data["nodes"])
		. += node["id"]

/datum/unit_test/starmap_homeworlds
	name = "STARMAP: Homeworlds Shall Be Valid"

/datum/unit_test/starmap_homeworlds/start_test()
// Not every map includes the species mods that add a part of the homeworlds.
#if defined(MODPACK_RESOMI) && defined(MODPACK_TAJARA)
	var/list/homeworlds = get_starmap_homeworlds()
	var/fails = 0
	for(var/system_id in homeworlds)
		var/list/worlds = homeworlds[system_id]
		if(!islist(worlds) || !length(worlds))
			fails++
			log_bad("System '[system_id]' of homeworlds.json does not have a list of homeworlds.")
			continue
		for(var/world_name in worlds)
			var/singleton/cultural_info/homeworld = SSculture.get_culture(world_name)
			if(!istype(homeworld) || homeworld.category != TAG_HOMEWORLD)
				fails++
				log_bad("'[world_name]' of system '[system_id]' in homeworlds.json is not a homeworld.")

	if(fails)
		fail("[fails] invalid value(s) in homeworlds.json.")
	else
		pass("All homeworlds of homeworlds.json are valid.")
#else
	skip("This map does not have all the species of homeworlds.json.")
#endif
	return 1

/datum/unit_test/starmap_page
	name = "STARMAP: The Page Shall Come With Its Files"

/datum/unit_test/starmap_page/start_test()
	var/page = file2text('mods/starmap_background/map/starmap.html')
	var/datum/asset/simple/starmap/map = get_asset_datum(/datum/asset/simple/starmap)
	var/regex/links = regex(@{"(?:src|href)="(starmap[^"]*)""}, "g")
	var/found = 0
	var/fails = 0
	while(links.Find(page))
		found++
		var/datum/asset_cache_item/item = map.assets[links.group[1]]
		if(!istype(item) || !item.legacy || !item.keep_local_name)
			fails++
			log_bad("map/starmap.html loads '[links.group[1]]', which is not sent to the player under this name.")
	// With the placeholder left in it the page knows that the character comes from the window around it.
	if(!findtext(page, "\"%STARMAP_CTX%\""))
		fails++
		log_bad("map/starmap.html has no \"%STARMAP_CTX%\".")

	if(!found || fails)
		fail("map/starmap.html does not fit the game: [found] file(s), [fails] error(s).")
	else
		pass("map/starmap.html comes with its [found] files.")
	return 1

/datum/unit_test/starmap_wiki
	name = "STARMAP: Only The Wiki Shall Open"

/datum/unit_test/starmap_wiki/start_test()
	var/fails = 0
	for(var/address in list(null, 5, "", "https://example.com/", "javascript:alert(1)", "https://sierra.celadon.pro.example.com/", " https://sierra.celadon.pro/"))
		if(open_starmap_wiki(null, address))
			fails++
			log_bad("'[address]' was opened.")
	if(fails)
		fail("[fails] address(es) outside the wiki were opened.")
	else
		pass("No address outside the wiki was opened.")
	return 1
