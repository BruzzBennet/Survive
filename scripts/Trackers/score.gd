extends Node

const SAVEFILE = "user://savefile.save"
const MON_SAVE_DIR = "user://saved_mons/"
const DECK_SAVE_DIR = "user://saved_deck/"

var actual = 0
var highest = 0

var saved_mons: Array[Equipment] = []
var max_saved_mons := 8
var current_deck: Array[Equipment] = []


func _ready() -> void:
	DirAccess.open("user://").make_dir_recursive("saved_mons")
	DirAccess.open("user://").make_dir_recursive("saved_deck")
	load_data()
	actual=0


func increaseBy(points):
	actual += points

func check():
	if actual > highest:
		highest = actual
		save_data()


func get_mon_path(slot: int) -> String:
	return MON_SAVE_DIR + "mon_" + str(slot) + ".tres"

func get_deck_path(slot: int) -> String:
	return DECK_SAVE_DIR + "mon_" + str(slot) + ".tres"

func save_data():
	var mon_paths: Array[String] = []
	var deck_paths: Array[String] = []

	for i in range(max_saved_mons):
		var path = get_mon_path(i)

		if saved_mons[i] != null:
			mon_paths.append(path)
		else:
			mon_paths.append("")

	for i in range(3):
		var path = get_deck_path(i)

		if current_deck[i] != null:
			var error = ResourceSaver.save(current_deck[i], path)

			if error != OK:
				print("Couldn't save deck Equipment: ", error)
				deck_paths.append("")
				continue

			deck_paths.append(path)
		else:
			deck_paths.append("")

	var data = {
		"actual": actual,
		"highest": highest,
		"mon_paths": mon_paths,
		"deck_paths": deck_paths
	}

	var file = FileAccess.open(SAVEFILE, FileAccess.WRITE)

	if file == null:
		print("Couldn't open save file: ", FileAccess.get_open_error())
		return

	file.store_var(data)
	file.close()


func load_data():
	current_deck.clear()
	current_deck.resize(3)
	saved_mons.clear()
	saved_mons.resize(max_saved_mons)

	if not FileAccess.file_exists(SAVEFILE):
		save_data()
		return

	var file = FileAccess.open(SAVEFILE, FileAccess.READ)

	if file == null:
		return

	var data = file.get_var()
	file.close()

	if not data is Dictionary:
		print("Invalid save data")
		return

	actual = data.get("actual", 0)
	highest = data.get("highest", 0)

	var mon_paths = data.get("mon_paths", [])

	for i in range(min(mon_paths.size(), max_saved_mons)):
		var path = mon_paths[i]

		if path == "":
			continue

		if ResourceLoader.exists(path):
			saved_mons[i] = ResourceLoader.load(path) as Equipment

			if saved_mons[i] == null:
				print("Couldn't load Equipment in slot: ", i)
		else:
			print("Missing Equipment file: ", path)

	var deck_paths = data.get("deck_paths", [])

	for i in range(min(deck_paths.size(), 3)):
		var path = deck_paths[i]

		if path == "":
			continue

		if ResourceLoader.exists(path):
			current_deck[i] = ResourceLoader.load(path) as Equipment

			if current_deck[i] == null:
				print("Couldn't load Equipment in slot: ", i)
		else:
			print("Missing Equipment file: ", path)

	# print("GLOBAL deck: "+str(GLOBAL.deck))
	# # GLOBAL.deck=current_deck
	# print("|current deck: "+str(current_deck))

	for i in range(3):
		if current_deck[i]!=null:
			GLOBAL.deck.append(current_deck[i])
		else:
			break
	# print("|GLOBAL deck: "+str(GLOBAL.deck))

func save_mon(mon: Equipment):
	for i in range(max_saved_mons):
		if saved_mons[i] == null:
			var path = get_mon_path(i)

			var error = ResourceSaver.save(mon, path)

			if error != OK:
				print("Couldn't save Equipment: ", error)
				return

			saved_mons[i] = mon
			save_data()
			return

func remove_mon(index_num:int):
	if index_num >= 0 and index_num < saved_mons.size():
		saved_mons[index_num]=null
		save_data()

func heal_mons():
	for i in range(max_saved_mons):
		if saved_mons[i] != null:
			saved_mons[i].current_ammo+=GLOBAL.current_level*1.5
			var error = ResourceSaver.save(saved_mons[i], get_mon_path(i))

			if error != OK:
				print("Couldn't save healed Equipment: ", error)
	save_data()

func save_deck():
	current_deck.clear()
	current_deck.resize(3)
	for i in range(3):
		if i <= GLOBAL.deck.size()-1:
			current_deck[i]=GLOBAL.deck[i]
		else:
			break
	save_data()
