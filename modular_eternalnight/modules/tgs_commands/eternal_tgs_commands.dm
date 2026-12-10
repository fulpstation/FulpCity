// HELPERS
// override default field constructor to accept inline bool because why the hell doesnt the default constructor
/datum/tgs_chat_embed/field/New(name, value, inline)
	. = ..(name,value)
	is_inline = inline

// bot for connecting discord to ckeys
/datum/tgs_chat_command/verify
	name = "verify"
	help_text = "Connects discord to your account on the game server"

/datum/tgs_chat_command/verify/Run(datum/tgs_chat_user/sender, params)
	// early returns ripped from accountlink.dm
	// config sanity checks
	if(!CONFIG_GET(flag/sql_enabled))
		return new /datum/tgs_message_content("This feature requires the SQL backend to be running.")
	if(!CONFIG_GET(string/discordbotcommandprefix))
		return new /datum/tgs_message_content("This feature is disabled.")
	// discord ss startup check
	if(!SSdiscord || !SSdiscord.reverify_cache)
		return new /datum/tgs_message_content("Wait for the Discord subsystem to finish initialising.")
	// check that the param looks like a token
	if(length(params) > 100 || splittext(params, "-").len != 6)
		return new /datum/tgs_message_content("That doesn't look like a valid token!")
	// do they already have a link record?
	var/possibleCkey = SSdiscord.lookup_ckey(sender.id)
	if(possibleCkey)
		return new /datum/tgs_message_content("This discord user is already linked to [possibleCkey]! Please contact an admin if that is incorrect!")
	// check if the provided token actually exists
	var/ckey = SSdiscord.find_discord_link_by_token(params, TRUE).ckey
	if(!ckey)
		return new /datum/tgs_message_content("No ckey found for the token you provided! It may have timed out!")
	// do the update
	var/datum/db_query/query_update_link_record = SSdbcore.NewQuery(
		"UPDATE [format_table_name("discord_links")] SET discord_id = :discord_id WHERE one_time_token = :token AND ckey = :ckey", list("discord_id" = sender.id, "token" = params, "ckey" = ckey)
	)
	if(!query_update_link_record.Execute())
		qdel(query_update_link_record)
		return new /datum/tgs_message_content("An error occurred while performing the update!")
	qdel(query_update_link_record)
	return new /datum/tgs_message_content("Successfully connected [sender.friendly_name] to [ckey]!")
	// is there sanity remaining? god help us all


// updog - ripped from my own code at fulpstation without security and shuttle stuff
/datum/tgs_chat_command/updog
	name = "updog"
	help_text = "get status of current round. like check but fancier."
	admin_only = FALSE

/datum/tgs_chat_command/updog/Run(datum/tgs_chat_user/sender, params)
	// ask me how this works in discord if you want a throttling
	var/datum/tgs_chat_embed/structure/embed_object = new
	embed_object.title = "Status Report - Round " + GLOB.round_id
	var/datum/tgs_chat_embed/footer/embed_object_footer = new("Brought to you by the admin cabal.")

	var/list/embed_object_fields = list()

	var/time = SSticker ? round((world.time-SSticker.round_start_time)/10) : 0
	time = time > 0 ? time : 0 //dont show negative time

	var/datum/tgs_chat_embed/field/embed_round_duration = new("Round Duration", add_leading(num2text(round(time/3600)), 2, "0")+ ":"+add_leading(num2text(round((time%3600)/60)), 2, "0")+":"+add_leading(num2text(round(time%60)), 2, "0"), TRUE )
	var/datum/tgs_chat_embed/field/embed_players = new("Active Players", num2text(GLOB.clients.len), TRUE)
	var/datum/tgs_chat_embed/field/embed_map = new("Map", SSmapping.current_map.map_name || "Loading...", TRUE)

	var/datum/tgs_chat_embed/field/embed_time_dilation = new("Time Dilation", num2text(round(SStime_track.time_dilation_current,1))+"%", TRUE)
	var/list/adm = get_admin_counts()
	var/list/presentmins = adm["present"]
	var/list/afkmins = adm["afk"]
	var/datum/tgs_chat_embed/field/embed_admins = new("Admins", num2text(presentmins + afkmins), TRUE)

	embed_object_fields.Add(embed_round_duration, embed_players, embed_map, embed_time_dilation, embed_admins)
	embed_object.fields = embed_object_fields
	embed_object.footer = embed_object_footer

	var/datum/tgs_message_content/message_draft = new("")
	message_draft.embed = embed_object

	return message_draft
