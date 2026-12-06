AddCSLuaFile()

gentoi_slowdownfunctions_initialize({
    ["Name"] = "Agatha_pill_nick",
    ["SetupMove"] = function(ply, mv, cmd)
        if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then
            mv:SetForwardSpeed(0)
            mv:SetSideSpeed(0)
            mv:SetUpSpeed(0)
            mv:SetButtons(0)
        end
    end,
    ["CreateMove"] = function(ply,cmd)
        if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then
            cmd:SetForwardMove(0)
            cmd:SetSideMove(0)
            cmd:SetUpMove(0)
            cmd:ClearButtons()
        end
    end,
})