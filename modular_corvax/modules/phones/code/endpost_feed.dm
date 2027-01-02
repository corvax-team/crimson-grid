/// Posts the feed keeps; the oldest one goes when a new one comes
#define ENDPOST_MAX_POSTS 50
/// Comments a post keeps; the oldest one goes when a new one comes
#define ENDPOST_MAX_COMMENTS 30
/// Longest post or comment, in characters
#define ENDPOST_MAX_LENGTH 140
/// How long changes to the feed gather before it goes out to open phones in one go
#define ENDPOST_PUSH_DELAY (1 SECONDS)
/// How long likes gather before the feed goes out to everyone: a like is not worth a send to the whole city
#define ENDPOST_LIKE_PUSH_DELAY (10 SECONDS)
/// A delivery of a phone's state that has not ended by now is taken for lost, so a new one may start
#define ENDPOST_DELIVERY_TIMEOUT (15 SECONDS)
/// How often one person may post, comment and like
#define ENDPOST_POST_COOLDOWN (30 SECONDS)
#define ENDPOST_COMMENT_COOLDOWN (5 SECONDS)
#define ENDPOST_LIKE_COOLDOWN (1 SECONDS)
/// How often one phone hears about replies from one and the same person
#define ENDPOST_REPLY_NOTIFY_COOLDOWN (5 SECONDS)

/obj/item/smartphone
	/// TRUE while the EndPost app is on screen: only then is the feed sent to the window
	var/endpost_open = FALSE
	/// When the phone's state started on its way to the open windows; far in the past when nothing is on its way
	var/phone_state_delivering = -INFINITY
	/// The state changed again while it was being delivered
	var/phone_state_stale = FALSE

// Globals rather than subsystem vars: when the MC restarts, the darkpack SSphones Recover() carries over only its own lists. A counter starting from 1 again would give new posts the ids of old ones
/// Number the next post or comment gets. Posts are found by it: their place in the feed shifts as old ones go
GLOBAL_VAR_INIT(endpost_next_id, 1)
/// When each person may next do each thing in EndPost, keyed by "ckey:what". Kept by person rather than by phone, so a handful of phones buys nothing
GLOBAL_LIST_EMPTY(endpost_cooldowns)

/**
 * Whether `user` may do `kind` again yet. When they may, the wait for the next time starts.
 */
/proc/endpost_cooldown_ready(mob/user, kind, delay)
	var/key = "[user.ckey || REF(user)]:[kind]"
	if(GLOB.endpost_cooldowns[key] > world.time)
		return FALSE
	GLOB.endpost_cooldowns[key] = world.time + delay
	return TRUE

/**
 * Puts a post into the feed and shows the new feed to every phone that has it open.
 *
 * post is list("body", "date", "time", "author"), with optionally "owner" (a weakref to the account that wrote it),
 * "number" (the phone number it was written from) and "admin" (written from an EndPost admin account).
 */
/proc/endpost_publish(list/post)
	post["id"] = GLOB.endpost_next_id++
	post["comments"] = list()
	/// Weakrefs to the phones that liked it
	post["likes"] = list()
	SSphones.endpost_posts += list(post)
	if(length(SSphones.endpost_posts) > ENDPOST_MAX_POSTS)
		endpost_release_photos(SSphones.endpost_posts[1])
		SSphones.endpost_posts.Cut(1, 2)
	endpost_push_feed()

/// The feed has changed. Changes coming close together go out as one update a moment later, so likes and comments in a row cost one send each, not one apiece
/proc/endpost_push_feed()
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(endpost_send_feed)), ENDPOST_PUSH_DELAY, TIMER_UNIQUE)

/**
 * Sends the feed to every phone and computer with the EndPost app on screen.
 *
 * A full feed takes about 20 ms per reader, so many readers are served over several ticks.
 */
/proc/endpost_send_feed()
	for(var/obj/item/smartphone/phone as anything in GLOB.phones_list.Copy())
		if(QDELETED(phone) || !phone.endpost_open)
			continue
		phone.push_phone_state()
		CHECK_TICK
	for(var/datum/pc_program/endpost/program as anything in GLOB.endpost_programs.Copy())
		if(QDELETED(program))
			continue
		program.push_feed()
		CHECK_TICK

/// Sends the feed only to the devices signed in to this account
/proc/endpost_refresh_account(datum/account)
	var/obj/item/smartphone/phone = account
	if(istype(phone) && phone.endpost_open)
		phone.push_phone_state()
	for(var/datum/pc_program/endpost/program as anything in GLOB.endpost_programs)
		if(program.get_account() == account)
			program.push_feed()

/proc/endpost_find_post(id)
	for(var/list/post as anything in SSphones.endpost_posts)
		if(post["id"] == id)
			return post

/proc/endpost_find_comment(list/post, id)
	for(var/list/comment as anything in post["comments"])
		if(comment["id"] == id)
			return comment

/**
 * The feed as one account sees it, ready for a window.
 *
 * Arguments:
 * * account - A phone or an EndPost admin account. Null for somebody who has not signed in.
 * * show_numbers - Tell the phone numbers the posts and comments were written from.
 */
/proc/endpost_feed_data(datum/account, show_numbers = FALSE)
	var/datum/weakref/account_ref = WEAKREF(account)
	var/list/feed = list()
	for(var/list/post as anything in SSphones.endpost_posts)
		var/list/comments = list()
		for(var/list/comment as anything in post["comments"])
			var/list/comment_data = endpost_entry_data(comment, account, show_numbers)
			comment_data["reply_to"] = comment["reply_to"]
			UNTYPED_LIST_ADD(comments, comment_data)
		var/list/likes = post["likes"]
		var/list/post_data = endpost_entry_data(post, account, show_numbers)
		post_data["date"] = post["date"]
		post_data["likes"] = length(likes)
		post_data["liked"] = !isnull(account_ref) && (account_ref in likes)
		post_data["comments"] = comments
		UNTYPED_LIST_ADD(feed, post_data)
	return feed

/// What a post and a comment have in common
/proc/endpost_entry_data(list/entry, datum/account, show_numbers)
	return list(
		"id" = entry["id"],
		"author" = entry["author"],
		"admin" = entry["admin"],
		"body" = entry["body"],
		"time" = entry["time"],
		"mine" = endpost_owns(entry, account),
		"photo" = endpost_photo_url(entry),
		"number" = show_numbers ? entry["number"] : null,
	)

/obj/item/smartphone/ui_static_data(mob/user)
	. = ..()
	.["posts"] = endpost_open ? endpost_feed_data(src) : list()

/obj/item/smartphone/ui_close(mob/user)
	. = ..()
	endpost_open = FALSE

/// Sends the phone's static data (the EndPost feed, photos, group chats) to everyone looking at it. Goes around the static data throttle: that one covers the screen with a loading notice
/obj/item/smartphone/proc/push_phone_state()
	// One delivery at a time: whatever changes while it runs goes out in one more pass after it
	if(world.time < phone_state_delivering + ENDPOST_DELIVERY_TIMEOUT)
		phone_state_stale = TRUE
		return
	phone_state_delivering = world.time
	INVOKE_ASYNC(src, PROC_REF(deliver_phone_state))

/// Photos go ahead of the data naming them: a window told of a picture it has not received yet shows a broken one for good
/obj/item/smartphone/proc/deliver_phone_state()
	do
		phone_state_stale = FALSE
		for(var/datum/tgui/viewer as anything in open_uis?.Copy())
			deliver_phone_photos(viewer.user)
			if(!QDELETED(viewer))
				viewer.send_full_update(always_instant = TRUE)
	while(phone_state_stale && !QDELETED(src))
	phone_state_delivering = -INFINITY

/// Lets go of the photos of a post or comment that is leaving the feed
/proc/endpost_release_photos(list/entry)
	var/datum/phone_photo/photo = entry["photo"]
	photo?.release()
	entry["photo"] = null
	for(var/list/comment as anything in entry["comments"])
		endpost_release_photos(comment)

/// Whether this account wrote the post or comment, and may delete it
/proc/endpost_owns(list/entry, datum/account)
	var/datum/weakref/owner = entry["owner"]
	return account && owner?.resolve() == account

/// Url of the photo attached to a post or comment, null when there is none
/proc/endpost_photo_url(list/entry)
	var/datum/phone_photo/photo = entry["photo"]
	return photo?.url()

/// Asset names of every photo in the feed
/proc/endpost_photo_assets()
	var/list/names = list()
	for(var/list/post as anything in SSphones.endpost_posts)
		for(var/list/entry as anything in list(post) + post["comments"])
			var/datum/phone_photo/photo = entry["photo"]
			if(photo)
				names |= photo.asset_name
	return names

/obj/item/smartphone/ui_act(action, params, datum/tgui/ui)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	switch(action)
		if("endpost_open")
			endpost_open = TRUE
			push_phone_state()
			return TRUE

		if("endpost_close")
			endpost_open = FALSE
			return TRUE
	return endpost_act(action, params, user, src, src, endpost_username, find_gallery_photo(params["photo"]))

/**
 * Does what a press in the EndPost app asks for, on a phone or a computer.
 *
 * Returns TRUE when the action was the app's, whether or not it was allowed.
 *
 * Arguments:
 * * action, params - As the window sent them.
 * * user - Who pressed. Limits on how often one may post are kept per person.
 * * device - The phone or computer in use, for balloons.
 * * account - Whose account it is: a phone or an EndPost admin account. Null when nobody has signed in.
 * * username - Name the account posts under. Null when it has none yet.
 * * photo - Photo attached to the post or comment, if any.
 */
/proc/endpost_act(action, list/params, mob/user, atom/device, datum/account, username, datum/phone_photo/photo)
	var/datum/endpost_admin/admin_account = account
	// On a computer rights come from the account in use alone. A server admin moderates from any phone, as before
	var/may_moderate = istype(admin_account) || (istype(device, /obj/item/smartphone) && is_admin(user.client))
	switch(action)
		if("submit_post")
			var/body = endpost_clean_text(params["body"])
			if(!(body || photo) || !username)
				return TRUE
			if(!endpost_cooldown_ready(user, "post", ENDPOST_POST_COOLDOWN))
				device.balloon_alert(user, "слишком часто!")
				return TRUE
			var/list/post = endpost_new_entry(account, username, body, photo)
			post["date"] = phone_date_ru()
			endpost_publish(post)
			log_phone("[key_name(user)] submitted a new endpost: [body][photo ? " with photo [photo.asset_name]" : ""] as [username] from [device] [loc_name(user)]")
			endpost_notify_phones(username, body || "Фотография", account)
			return TRUE

		if("endpost_like")
			var/list/post = endpost_find_post(params["post"])
			if(!post || !account || !endpost_cooldown_ready(user, "like", ENDPOST_LIKE_COOLDOWN))
				return TRUE
			// A like belongs to the account, as posts do: one per account, and a second press takes it back. Nobody is notified of it
			var/list/likes = post["likes"]
			var/datum/weakref/ours = WEAKREF(account)
			if(ours in likes)
				likes -= ours
			else
				likes += ours
			// The one who pressed sees it at once; the rest of the city gets likes in batches
			endpost_refresh_account(account)
			addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(endpost_send_feed)), ENDPOST_LIKE_PUSH_DELAY, TIMER_UNIQUE)
			return TRUE

		if("endpost_comment")
			var/list/post = endpost_find_post(params["post"])
			var/body = endpost_clean_text(params["body"])
			if(!post || !(body || photo) || !username)
				return TRUE
			if(!endpost_cooldown_ready(user, "comment", ENDPOST_COMMENT_COOLDOWN))
				device.balloon_alert(user, "слишком часто!")
				return TRUE
			// A reply is a comment like any other, with the name of whoever it answers in front
			var/list/answered = endpost_find_comment(post, params["reply_to"])
			var/list/comment = endpost_new_entry(account, username, body, photo)
			comment["id"] = GLOB.endpost_next_id++
			comment["reply_to"] = answered?["author"]
			var/list/comments = post["comments"]
			comments += list(comment)
			if(length(comments) > ENDPOST_MAX_COMMENTS)
				endpost_release_photos(comments[1])
				comments.Cut(1, 2)
			log_phone("[key_name(user)] commented on the endpost by [post["author"]][answered ? " in reply to [answered["author"]]" : ""]: [body][photo ? " with photo [photo.asset_name]" : ""] as [username] from [device] [loc_name(user)]")
			endpost_push_feed()
			// A reply is heard by whoever it answers, a plain comment by the post's author: if they keep EndPost notifications on, and about one person at most once in a while
			var/datum/weakref/heard_ref = answered ? answered["owner"] : post["owner"]
			var/obj/item/smartphone/heard_phone = heard_ref?.resolve()
			// An admin account has no phone to ring
			if(istype(heard_phone) && heard_phone != account && heard_phone.sim_card && heard_phone.endpost_notifications \
				&& endpost_cooldown_ready(user, "reply:[REF(heard_phone)]", ENDPOST_REPLY_NOTIFY_COOLDOWN))
				heard_phone.receive_notification("EndPost", "ответ от [username]", body || "Фотография")
			return TRUE

		if("endpost_delete")
			var/list/post = endpost_find_post(params["post"])
			if(!post || !(endpost_owns(post, account) || may_moderate))
				return TRUE
			SSphones.endpost_posts -= list(post)
			endpost_release_photos(post)
			log_phone("[key_name(user)] removed an endpost: [post["body"]] by [post["author"]] as [username || "nobody"] [loc_name(user)]", list("author" = post["author"], "body" = post["body"]))
			endpost_push_feed()
			return TRUE

		if("endpost_delete_comment")
			var/list/post = endpost_find_post(params["post"])
			var/list/comment = post && endpost_find_comment(post, params["comment"])
			if(!comment || !(endpost_owns(comment, account) || may_moderate))
				return TRUE
			post["comments"] -= list(comment)
			endpost_release_photos(comment)
			log_phone("[key_name(user)] removed a comment: [comment["body"]] by [comment["author"]] as [username || "nobody"] [loc_name(user)]")
			endpost_push_feed()
			return TRUE

	return FALSE

/// A post or comment by this account, written now. The caller adds what only one of the two has
/proc/endpost_new_entry(datum/account, username, body, datum/phone_photo/photo)
	var/obj/item/smartphone/phone = account
	var/number = istype(phone) ? phone.sim_card?.phone_number : null
	endpost_note_number(username, number)
	return list(
		"body" = body || "",
		"time" = server_timestamp("hh:mm", ic_time = TRUE),
		"author" = username,
		"owner" = WEAKREF(account),
		"number" = number,
		"admin" = istype(account, /datum/endpost_admin),
		"photo" = photo?.hold(),
	)

/// A post or comment as typed, trimmed to the length the feed allows. Null when nothing is left
/proc/endpost_clean_text(text)
	if(!istext(text))
		return null
	text = trim(copytext_char(text, 1, ENDPOST_MAX_LENGTH + 1))
	return length(text) ? text : null

#undef ENDPOST_MAX_POSTS
#undef ENDPOST_MAX_COMMENTS
#undef ENDPOST_MAX_LENGTH
#undef ENDPOST_PUSH_DELAY
#undef ENDPOST_LIKE_PUSH_DELAY
#undef ENDPOST_DELIVERY_TIMEOUT
#undef ENDPOST_POST_COOLDOWN
#undef ENDPOST_COMMENT_COOLDOWN
#undef ENDPOST_LIKE_COOLDOWN
#undef ENDPOST_REPLY_NOTIFY_COOLDOWN
