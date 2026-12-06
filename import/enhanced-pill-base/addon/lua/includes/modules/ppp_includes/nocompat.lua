-- Does what compat.lua used to without being so aggressive about compatability.
-- If another addon wants to break things, IT CAN!
AddCSLuaFile()

-- This will let us use the noclip key to exit morphs,
-- while letting other mods that disable noclip do their thing.
if CLIENT then
    local noclip_btns = {}

    for i = KEY_FIRST, BUTTON_CODE_LAST do
        if input.LookupKeyBinding(i) == "noclip" then
            table.insert(noclip_btns, i)
        end
    end

    hook.Add("CreateMove", "momo_exit_check", function()
        if vgui.GetKeyboardFocus() == nil and not gui.IsGameUIVisible() then
            for _, key in pairs(noclip_btns) do
                if input.WasKeyPressed(key) then
                    timer.Simple(0, function()
                        RunConsoleCommand("pk_pill_restore")
                    end)

                    break
                end
            end
        end
    end)
end

-- Still dont let people noclip while morphed
hook.Add("PlayerNoClip", "momo_block_noclip", function(ply)
    if IsValid(pk_pills.getMappedEnt(ply)) then return false end
end)

-- Them hooks
if CLIENT then
    hook.Add("Move", "momo_cache_pitch", function(ply, mv)
        if ply == LocalPlayer() then
            ply.pk_lastPredictedPitch = mv:GetAngles().p
        end
    end)

end

-- Returns a model-space camera anchor for player and physics pills. A pill
-- can set `camera.orbitBone = "BoneName"`; otherwise the first bone whose
-- name contains `head` or `neck` is used. If neither exists, CalcView keeps
-- its normal anchor.
local function GetPillCameraOrbitAnchor(ent, fallback)
    local boneOrbitConVar = pk_pills.convars.cl_bone_orbit_camera
    if not boneOrbitConVar or not boneOrbitConVar:GetBool() then return fallback end

    local puppet = ent.GetPuppet and ent:GetPuppet()
    if not IsValid(puppet) then puppet = ent end
    if not IsValid(puppet) then return fallback end

    local camera = ent.formTable and ent.formTable.camera or {}
    local requestedBone = camera.orbitBone
    local model = puppet:GetModel() or ""

    -- A newly-created puppet can report no usable bones for its first few
    -- frames. Keep searching until one is found instead of caching failure.
    if puppet.pk_pillCameraOrbitModel ~= model
        or puppet.pk_pillCameraOrbitRequestedBone ~= requestedBone
        or puppet.pk_pillCameraOrbitBone == nil then
        puppet.pk_pillCameraOrbitModel = model
        puppet.pk_pillCameraOrbitRequestedBone = requestedBone
        puppet.pk_pillCameraOrbitBone = nil

        local bone = requestedBone and puppet:LookupBone(requestedBone) or nil
        if not bone or bone < 0 then
            for index = 0, (puppet:GetBoneCount() or 0) - 1 do
                local boneName = string.lower(puppet:GetBoneName(index) or "")
                -- Match names containing either word (for example,
                -- ValveBiped.Bip01_Head1 or Neck_jnt), not only exact names.
                if string.find(boneName, "head", 1, true)
                    or string.find(boneName, "neck", 1, true) then
                    bone = index
                    break
                end
            end
        end

        if bone and bone >= 0 then
            puppet.pk_pillCameraOrbitBone = bone
        end
    end

    local bone = puppet.pk_pillCameraOrbitBone
    if not bone then return fallback end

    -- This is called from CalcView, so the returned bone position immediately
    -- becomes the third-person orbit anchor on the same frame it is found.
    puppet:SetupBones()
    local matrix = puppet:GetBoneMatrix(bone)
    return matrix and matrix:GetTranslation() or fallback
end

hook.Add("CalcView", "momo_calcview", function(ply, pos, ang, fov, nearZ, farZ)
    local ent = pk_pills.getMappedEnt(LocalPlayer())
    if IsValid(ent) and ply:GetViewEntity() == ply then
        local startpos
        if ent.formTable.type == "phys" then
            startpos = ent:LocalToWorld(ent.formTable.camera and ent.formTable.camera.offset or Vector(0, 0, 0))
        else
            startpos = pos
        end
        startpos = GetPillCameraOrbitAnchor(ent, startpos)
        if pk_pills.convars.cl_thirdperson:GetBool() then
            local dist
            if ent.formTable.type == "phys" and ent.formTable.camera and ent.formTable.camera.distFromSize then
                dist = ent:BoundingRadius() * 5
            else
                dist = ent.formTable.camera and ent.formTable.camera.dist or 100
            end
            local renderAng = Angle(ang.p, ang.y, ang.r)
            local improvedChargeActive = ent.GetChargeTime
                and ent.GetImprCharging
                and ent.GetImprChargeExpiration
                and ent:GetChargeTime() ~= 0
                and ent:GetImprCharging()
                and ent:GetImprChargeExpiration() > CurTime()
            if improvedChargeActive then
                -- Use the pitch captured during Move (same tick that drove ent's
                -- own orientation) instead of a fresh ply:EyeAngles() read here.
                -- The expiration check prevents stale charge state from
                -- affecting the camera after a charge has ended.
                renderAng.p = ply.pk_lastPredictedPitch or ang.p
            end
            local underslung = ent.formTable.camera and ent.formTable.camera.underslung
            local offset = LocalToWorld(Vector(-dist, 0, underslung and -dist / 5 or dist / 5), Angle(0, 0, 0), Vector(0, 0, 0), renderAng)
            local tr = util.TraceHull({
                start = startpos,
                endpos = startpos + offset,
                filter = ent.camTraceFilter,
                mins = Vector(-5, -5, -5),
                maxs = Vector(5, 5, 5),
                mask = MASK_VISIBLE
            })
            local view = {}
            view.origin = tr.HitPos
            view.angles = renderAng
            view.fov = fov
            view.drawviewer = true
            return view
        end
    end
end)
--[[
hook.Add("CalcViewModelView","momo_calcviewmodel",function(wep,vm,oldPos,oldAng,pos,ang)
    local ent = pk_pills.getMappedEnt(LocalPlayer())
    local ply = wep.Owner
    if (IsValid(ent) and ply:GetViewEntity()==ply and pk_pills.convars.cl_thirdperson:GetBool()) then
        return oldPos+oldAng:Forward()*-1000,ang
    end
end)]]
