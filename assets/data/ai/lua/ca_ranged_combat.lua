-- SPDX-License-Identifier: GPL-2.0-or-later
-- Additional candidate for the two-hex RCA profile. The standard combat
-- candidate still handles adjacent attacks and coordinated melee attacks.
local AH = wesnoth.require "ai/lua/ai_helper.lua"
local LS = wesnoth.require "location_set"
local distance = wesnoth.map.distance_between
local ca = {}
local plan

local function can_shoot(unit)
    for _, weapon in ipairs(unit.attacks) do
        if weapon.range == "ranged" and weapon.attack_weight > 0 then return true end
    end
    return false
end

local function value(attacker, target, damage_taken, damage_dealt, aggression)
    local gain = (target.hitpoints - damage_dealt.average_hp) / target.max_hitpoints + damage_dealt.hp_chance[0]
    local loss = (attacker.hitpoints - damage_taken.average_hp) / attacker.max_hitpoints + damage_taken.hp_chance[0]
    return gain * target.cost - (1 - aggression) * loss * attacker.cost
end

function ca:evaluation(cfg, data, filter_own)
    plan = nil
    local enabled = false
    for _, mod in ipairs(wesnoth.scenario.modifications) do
        if mod.id == "two_hex_attacks" then enabled = true; break end
    end
    if not enabled then return 0 end
    local attacks = ai.aspects.attacks
    local avoid = LS.of_pairs(ai.aspects.avoid)
    local best = 0
    for _, unit in ipairs(attacks.own) do
        if unit.attacks_left > 0 and not unit.status.petrified and unit:matches(filter_own)
            and not (unit.canrecruit and AH.is_passive_leader(ai.aspects.passive_leader, unit.id))
            and can_shoot(unit) then
            local aggression = unit.canrecruit and ai.aspects.leader_aggression or ai.aspects.aggression
            local targets, adjacent = {}, 0
            for _, enemy in ipairs(attacks.enemy) do
                local d = distance(unit, enemy)
                if d <= unit.moves + 2 and not enemy.status.petrified and AH.is_visible_unit(unit.side, enemy) then
                    if d == 1 then
                        local a, b = wesnoth.simulate_combat(unit, enemy)
                        adjacent = math.max(adjacent, value(unit, enemy, a, b, aggression))
                    else
                        targets[#targets + 1] = enemy
                    end
                end
            end
            if #targets > 0 then
                wesnoth.interface.handle_user_interact()
                local copy = unit:clone()
                -- Keep one firing position per target. Prefer staying put, then
                -- cover and remaining movement. Never move an ally out of the way.
                local positions = {}
                for _, hex in ipairs(wesnoth.paths.find_reach(unit)) do
                    local x, y = hex[1], hex[2]
                    local staying = x == unit.x and y == unit.y
                    if staying or (not avoid:get(x, y) and not AH.is_visible_unit(unit.side, wesnoth.units.get(x, y))) then
                        for i, target in ipairs(targets) do
                            if distance(x, y, target.x, target.y) == 2 then
                                local rating = staying and 10000 or unit:defense_on(wesnoth.current.map[hex]) * 2 + (hex[3] or 0)
                                if not positions[i] or rating > positions[i].rating then
                                    positions[i] = { x=x, y=y, rating=rating, moves=hex[3] or 0 }
                                end
                            end
                        end
                    end
                end
                for i, target in ipairs(targets) do
                    local dst = positions[i]
                    if dst then
                        copy.x, copy.y, copy.moves = dst.x, dst.y, dst.moves
                        local a, b, weapon = wesnoth.simulate_combat(copy, target)
                        if weapon.number > 0 and weapon.weapon.range == "ranged" and a.hp_chance[0] <= math.max(0, aggression) then
                            local score = value(unit, target, a, b, aggression)
                            if score > best and score > adjacent then
                                best = score
                                plan = { src={unit.x, unit.y}, dst={dst.x, dst.y},
                                    target={target.x, target.y}, weapon=weapon.number }
                            end
                        end
                    end
                end
            end
        end
    end
    return plan and 100005 or 0
end

function ca:execution()
    local shot = plan
    plan = nil
    if shot then
        AH.robust_move_and_attack(ai, shot.src, shot.dst, shot.target, {weapon=shot.weapon})
    end
end

return ca
