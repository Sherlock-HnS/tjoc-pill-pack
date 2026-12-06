-- Sound scripts referenced by the models' footstep animation events, plus model
-- warm-up. The models play these by name; they only need to exist.

local function AddStepSound(name, files)
	sound.Add({
		name = name,
		channel = CHAN_USER_BASE + 10,
		volume = 1.0,
		sound = files,
	})
end

AddStepSound("GW.RMIgnited.WalkStep", {
	"LexiVex/TJOC/Footsteps/Step1.mp3",
	"LexiVex/TJOC/Footsteps/Step2.mp3",
	"LexiVex/TJOC/Footsteps/Step3.mp3",
	"LexiVex/TJOC/Footsteps/Step4.mp3",
	"LexiVex/TJOC/Footsteps/Step5.mp3",
	"LexiVex/TJOC/Footsteps/Step6.mp3",
})

AddStepSound("GW.RMIgnited.RunStep", {
	"LexiVex/TJOC/Footsteps/Run1.mp3",
	"LexiVex/TJOC/Footsteps/Run2.mp3",
	"LexiVex/TJOC/Footsteps/Run3.mp3",
	"LexiVex/TJOC/Footsteps/Run4.mp3",
	"LexiVex/TJOC/Footsteps/Run5.mp3",
	"LexiVex/TJOC/Footsteps/Run6.mp3",
})

AddStepSound("GW.RMIgnited.SprintStep", {
	"LexiVex/TJOC/Footsteps/TJOC_Fox_Step1.wav",
	"LexiVex/TJOC/Footsteps/TJOC_Fox_Step2.wav",
	"LexiVex/TJOC/Footsteps/TJOC_Fox_Step3.wav",
	"LexiVex/TJOC/Footsteps/TJOC_Fox_Step4.wav",
})

AddStepSound("GW.RMIgnited.LightRunStep", {
	"LexiVex/TJOC/Footsteps/FoxyRun1.wav",
	"LexiVex/TJOC/Footsteps/FoxyRun2.wav",
	"LexiVex/TJOC/Footsteps/FoxyRun3.wav",
})

AddStepSound("GW.RMIgnited.FoxyWalkStep", { "LexiVex/TJOC/Footsteps/FoxyAtticStepQuiet.wav" })
AddStepSound("GW.RMIgnited.FoxyRunStep", { "LexiVex/TJOC/Footsteps/FoxyAtticStep.wav" })
