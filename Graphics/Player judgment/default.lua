local c;
local player = Var "Player";

-- Simple, reliable judgment animations (avoiding complex metric commands that can corrupt state)
local function SimpleJudgeAnim(actor, isW1)
	actor:finishtweening():stopeffect()
	actor:diffusealpha(1):zoom(0.7)
	actor:linear(0.05):zoom(0.6)
	actor:sleep(0.4)
	actor:linear(0.15):diffusealpha(0)
	if isW1 then
		actor:glowshift():effectperiod(0.1):effectcolor1(1,1,1,0.3):effectcolor2(1,1,1,0)
	end
end

local JudgeCmds = {
	TapNoteScore_W1 = function(a) SimpleJudgeAnim(a, true) end;
	TapNoteScore_W2 = function(a) SimpleJudgeAnim(a, false) end;
	TapNoteScore_W3 = function(a) SimpleJudgeAnim(a, false) end;
	TapNoteScore_W4 = function(a) SimpleJudgeAnim(a, false) end;
	TapNoteScore_W5 = function(a) SimpleJudgeAnim(a, false) end;
	TapNoteScore_Miss = function(a) SimpleJudgeAnim(a, false) end;
};

--[[
local ProtimingCmds = {
	TapNoteScore_W1 = THEME:GetMetric( "Protiming", "ProtimingW1Command" );
	TapNoteScore_W2 = THEME:GetMetric( "Protiming", "ProtimingW2Command" );
	TapNoteScore_W3 = THEME:GetMetric( "Protiming", "ProtimingW3Command" );
	TapNoteScore_W4 = THEME:GetMetric( "Protiming", "ProtimingW4Command" );
	TapNoteScore_W5 = THEME:GetMetric( "Protiming", "ProtimingW5Command" );
	TapNoteScore_Miss = THEME:GetMetric( "Protiming", "ProtimingMissCommand" );
};
--]]

local TNSFrames = {
	TapNoteScore_W1 = 0;
	TapNoteScore_W2 = 1;
	TapNoteScore_W3 = 2;
	TapNoteScore_W4 = 3;
	TapNoteScore_W5 = 4;
	TapNoteScore_Miss = 5;
};
local t = Def.ActorFrame {
	LoadActor("Judgment") .. {
		Name="Judgment";
		InitCommand=cmd(pause;visible,false;);
		OnCommand=function(self)
			-- Force absolute position: bottom-left, closer to combo counter
			self:x(-SCREEN_CENTER_X + 85):y(182):zoom(0.6):shadowlength(0)
		end;
		ResetCommand=cmd(stopeffect;finishtweening;visible,false);
	};
	--[[
	LoadFont("Common Normal") .. {
		Name="ProtimingDisplay";
		Text="";
		InitCommand=cmd(visible,false);
		OnCommand=THEME:GetMetric("Protiming","ProtimingOnCommand");
		ResetCommand=cmd(finishtweening;stopeffect;visible,false);
	};
	--]]

	InitCommand = function(self)
		c = self:GetChildren();
	end;

	JudgmentMessageCommand=function(self, param)
		if param.Player ~= player then return end;
		if param.HoldNoteScore then return end;

		local iNumStates = c.Judgment:GetNumStates();
		local iFrame = TNSFrames[param.TapNoteScore];

		local iTapNoteOffset = param.TapNoteOffset;

		if not iFrame then return end
		-- Handle sprites with early/late distinction (12 or 14 states)
		if iNumStates == 12 or iNumStates == 14 then
			iFrame = iFrame * 2;
			if not param.Early then
				iFrame = iFrame + 1;
			end
		end

		c.Judgment:playcommand("Reset");

		c.Judgment:visible( true );
		c.Judgment:diffusealpha(1);  -- Ensure visible before animation
		c.Judgment:setstate( iFrame );
		JudgeCmds[param.TapNoteScore](c.Judgment);

		--[[
		c.ProtimingDisplay:settext( math.floor(math.abs(param.TapNoteOffset * 1000)) );
		ProtimingCmds[param.TapNoteScore](c.ProtimingDisplay);
		--]]
	end;
};

return t;
