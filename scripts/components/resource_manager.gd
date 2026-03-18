class_name ResourceManager
extends Object


static func load(path: String, type_hint: String = "Resource", cache_mode: ResourceLoader.CacheMode = ResourceLoader.CACHE_MODE_IGNORE) -> Resource:
	#print("Started loading %s" % path)
	var _res : Resource = ResourceLoader.load(remap_path(path), type_hint, cache_mode)
	#print("Loaded %s" % path)
	return(_res)

static func save(resource: Resource, path: String = "", flags: ResourceSaver.SaverFlags = ResourceSaver.SaverFlags.FLAG_NONE) -> void:
	#print ("Saving "+ path)
	var saving = ResourceSaver.save(resource, path, flags)
	if saving != OK:
		print('Error '+ path)
		print(saving)
	else:
		pass
		#print("Saved %s" % path)

static func remap_path(path : String) -> String:
	if not path.ends_with(".remap"):
		return path
	var __config_file = ConfigFile.new()
	__config_file.load(path)
	# Load the remapped file
	var __remapped_file_path = __config_file.get_value("remap", "path")
	__config_file = null
	return __remapped_file_path

#static func uid_to_path(UID : String) -> String:
	#print("\nUID  "+UID)
	#var path : String = ResourceUID.uid_to_path(UID)
	#print("path "+path)
	#return path

#static func path_to_uid(path : String) -> String:
	##print("\n"+path)
	#var UID : String = ResourceUID.path_to_uid(remap_path(path))
	##print(UID)
	#return UID
