<<
local A,V=wesnoth.wml_actions,wml.variables
function A.vc_raid(cfg)
    local army=wesnoth.sides[cfg.enemy]
    army.base_income=army.base_income-10
    A.message{speaker="narrator",message="Mina destruída. O lado "..cfg.enemy.." perde 10 de renda por turno."}
end

local pay={
    [5]={10,20,30},
    [10]={15,30,45},
    [15]={20,40,60},
    [20]={25,50,75},
    [25]={30,60,90},
    [30]={45,85,130},
    [35]={60,115,175},
    [40]={80,150,230},
    [45]={100,190,290},
    [50]={125,235,360},
}
local columns={
    [6]={"Walking Corpse","Vampire Bat","Skeleton"},
    [12]={"Skeleton","Skeleton Archer","Dark Adept"},
    [18]={"Revenant","Dark Adept","Bone Shooter"},
    [22]={"Deathblade","Bone Shooter","Necrophage"},
    [26]={"Deathblade","Dark Sorcerer","Wraith"},
    [31]={"Bone Shooter","Wraith","Ghast"},
    [35]={"Draug","Dark Sorcerer","Banebow"},
    [39]={"Banebow","Draug","Spectre"},
    [42]={"Spectre","Banebow","Nightgaunt"},
    [45]={"Draug","Ghast","Spectre"},
    [47]={"Nightgaunt","Spectre","Banebow"},
}
local unlock={
    [7]="Soulless",[9]="Skeleton",[11]="Skeleton Archer",[13]="Ghoul",[15]="Dark Adept",
    [17]="Necrophage,Bone Shooter,Revenant",[26]="Deathblade,Dark Sorcerer",[27]="Chocobone",
    [31]="Wraith,Shadow",[36]="Draug,Banebow",[41]="Ghast,Nightgaunt",[46]="Spectre"
}
-- Counterparts for the original northeastern and southwestern orc armies.
local orcs={
    ["Walking Corpse"]="Goblin Spearman",["Vampire Bat"]="Wolf Rider",Soulless="Goblin Rouser",
    Skeleton="Orcish Grunt",["Skeleton Archer"]="Orcish Archer",Ghoul="Troll Whelp",
    ["Dark Adept"]="Orcish Assassin",Necrophage="Troll",["Bone Shooter"]="Orcish Crossbowman",
    Revenant="Orcish Warrior",Deathblade="Goblin Knight",["Dark Sorcerer"]="Orcish Slayer",
    Wraith="Troll Rocklobber",Shadow="Goblin Pillager",Draug="Orcish Warlord",
    Banebow="Orcish Slurbow",Ghast="Troll Warrior",Nightgaunt="Direwolf Rider",Spectre="Great Troll",
    Chocobone="Wolf Rider"
}
function A.vc_invasion()
    local turn=wesnoth.current.turn
    if V.vc_invasion_turn==turn then return end
    V.vc_invasion_turn=turn
    local difficulty=({easy=1,normal=2,hard=3})[V.vc_difficulty] or 2
    for s=5,4+V.vc_count do
        local leader=wesnoth.units.find_on_map{side=s,canrecruit=true}[1]
        if leader then
            local function roster(ids)
                if s==6 or s==7 then return (ids:gsub("[^,]+",orcs)) end
                return ids
            end
            if pay[turn] then A.gold{side=s,amount=pay[turn][difficulty]} end
            if turn>=16 and turn%4==s-5 then
                local army=wesnoth.sides[s]
                army.base_income=army.base_income+1
            end
            if unlock[turn] then A.allow_recruit{side=s,type=roster(unlock[turn])} end
            if turn==13 then A.disallow_recruit{side=s,type=roster("Walking Corpse,Soulless")} end
            if turn==36 then A.disallow_recruit{side=s,type=roster("Skeleton,Skeleton Archer,Ghoul,Dark Adept")} end
            local function spawn(id)
                A.unit{side=s,type=roster(id),x=leader.x,y=leader.y,random_traits=false}
            end
            if columns[turn] then
                for i=1,difficulty do spawn(columns[turn][i]) end
                if turn>=35 then spawn("Deathblade") end
                if turn>=42 then spawn("Wraith") end
            end
        end
    end
    if columns[turn] then A.message{speaker="narrator",message="Os castelos inimigos receberam reforços."} end
end
>>