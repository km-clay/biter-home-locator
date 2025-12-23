script.on_init(function()
	storage.biter_to_nest = {}
	storage.player_lines = {}
	storage.player_last_selected_biter = {}
	storage.last_killed_biter_nest = nil
end)

script.on_configuration_changed(function(data)
	storage.biter_to_nest = storage.biter_to_nest or {}
	storage.player_lines = storage.player_lines or {}
	storage.player_last_selected_biter = storage.player_last_selected_biter or {}
	storage.last_killed_biter_nest = storage.last_killed_biter_nest or nil
end)

script.on_event(defines.events.on_selected_entity_changed,
function(event)
	local player = game.players[event.player_index]
	local selected = player.selected

	if storage.player_lines[event.player_index] then
		storage.player_lines[event.player_index]:destroy()
		storage.player_lines[event.player_index] = nil
	end

	if selected and storage.biter_to_nest[selected.unit_number] then
		storage.player_last_selected_biter[event.player_index] = selected.unit_number
		local nest = storage.biter_to_nest[selected.unit_number]
		if nest and nest.valid then
			storage.player_lines[event.player_index] = rendering.draw_line{
				color = {r = 1, g = 0, b = 0},
				width = 2,
				from = selected,
				to = nest,
				surface = selected.surface,
				players = {event.player_index}
			}
		end
	end
end)

script.on_event(defines.events.on_entity_spawned,
function(event)
	if event.entity and event.entity.type == "unit" and event.entity.force.name == "enemy" then
		storage.biter_to_nest[event.entity.unit_number] = event.spawner
	end
end)

script.on_event(defines.events.on_entity_died,
function(event)
	if event.entity and event.entity.unit_number and event.entity.force.name == "enemy" then
		if storage.biter_to_nest[event.entity.unit_number] then
			storage.last_killed_biter_nest = storage.biter_to_nest[event.entity.unit_number]
		end
		storage.biter_to_nest[event.entity.unit_number] = nil
	end
end)

script.on_event("ping-last-killed-biter-nest",
function(event)
	if not storage.last_killed_biter_nest or not storage.last_killed_biter_nest.valid then
		return
	end

	local player = game.players[event.player_index]
	player.add_custom_alert(storage.last_killed_biter_nest, {type="virtual", name="signal-info"}, "Last Killed Biter's Nest", true)
end)

script.on_event("ping-biter-nest",
function(event)
	local player = game.players[event.player_index]
	local last_hovered = storage.player_last_selected_biter[event.player_index]
	if not last_hovered then
		return
	end

	local nest = storage.biter_to_nest[last_hovered]

	if nest and nest.valid then
		player.add_custom_alert(nest, {type="virtual", name="signal-info"}, "Last Hovered Biter's Nest", true)
	end
end)
