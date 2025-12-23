-- CRT Optimized UI for DDR EXTREME
-- Lifebar vertical on RIGHT, Score and Progress bar vertical on LEFT
-- Adapted from Simply Love theme for 640x480 CRT displays

local t = Def.ActorFrame{}

-- Colors for P1/P2
local PlayerColors = {
	[PLAYER_1] = color("0.4,0.8,1.0,1"),  -- Cyan
	[PLAYER_2] = color("1.0,0.5,0.2,1"),  -- Orange
}

-- Layout constants - adjusted for CRT safe area (symmetric)
local LEFT_MARGIN = 40
local RIGHT_MARGIN = 40
local TOP_MARGIN = 45

-- Shared dimensions for symmetry
local BAR_WIDTH = 14
local BAR_HEIGHT = 200

for _, player in ipairs(GAMESTATE:GetHumanPlayers()) do
	local pn = ToEnumShortString(player)
	local pcolor = PlayerColors[player]
	local pss = STATSMAN:GetCurStageStats():GetPlayerStageStats(player)

	-- ========================================
	-- LIFEBAR (Vertical, RIGHT side of screen)
	-- ========================================
	local lifebar_x = SCREEN_RIGHT - RIGHT_MARGIN - BAR_WIDTH/2
	local lifebar_y = SCREEN_CENTER_Y

	local lifebar = Def.ActorFrame{
		Name="CRTLifebar_"..pn,
		InitCommand=function(self)
			self:xy(lifebar_x, lifebar_y):visible(false)
		end,
		OnCommand=function(self)
			self:visible(true)
			-- Set up swoosh animation with safety checks
			local swooshActor = self:GetChild("MeterSwoosh")
			if swooshActor then
				self:SetUpdateFunction(function(af)
					local ps = GAMESTATE:GetPlayerState(player)
					if not ps then return end
					local sp = ps:GetSongPosition()
					if not sp then return end
					local bps = sp:GetCurBPS()
					if not bps then return end
					local vel = -(bps * 0.5)
					if sp:GetFreeze() or sp:GetDelay() then vel = 0 end
					swooshActor:texcoordvelocity(0, vel)
				end)
			end
		end,

		-- Frame border
		Def.Quad{
			InitCommand=function(self)
				self:zoomto(BAR_WIDTH+4, BAR_HEIGHT+4):diffuse(1,1,1,1)
			end
		},
		-- Background
		Def.Quad{
			InitCommand=function(self)
				self:zoomto(BAR_WIDTH, BAR_HEIGHT):diffuse(0,0,0,1)
			end
		},

		-- Life meter fill (vertical - fills from bottom to top)
		Def.Quad{
			Name="MeterFill",
			InitCommand=function(self)
				self:zoomto(BAR_WIDTH, 0):diffuse(pcolor):vertalign(bottom)
				self:y(BAR_HEIGHT/2)
			end,
			HealthStateChangedMessageCommand=function(self, params)
				if params.PlayerNumber == player then
					-- Always use player color (Hot state white was blending with border)
					self:diffuse(pcolor)
				end
			end,
			LifeChangedMessageCommand=function(self, params)
				if params.Player == player then
					local life = params.LifeMeter:GetLife() * BAR_HEIGHT
					self:finishtweening():bouncebegin(0.1):zoomy(life)
				end
			end,
		},

		-- Swoosh texture overlay (vertical)
		LoadActor("swoosh.png")..{
			Name="MeterSwoosh",
			InitCommand=function(self)
				self:zoomto(BAR_WIDTH, BAR_HEIGHT)
					:diffusealpha(0.2)
					:vertalign(bottom)
					:y(BAR_HEIGHT/2)
					:rotationz(90)
					:customtexturerect(0,0,1,1)
			end,
			HealthStateChangedMessageCommand=function(self, params)
				if params.PlayerNumber == player then
					-- Keep swoosh subtle always (Hot state full alpha was too bright)
					self:diffusealpha(0.3)
				end
			end,
			LifeChangedMessageCommand=function(self, params)
				if params.Player == player then
					local life = params.LifeMeter:GetLife() * BAR_HEIGHT
					self:finishtweening():bouncebegin(0.1):zoomto(BAR_WIDTH, life)
				end
			end
		}
	}
	t[#t+1] = lifebar

	-- ========================================
	-- SCORE (LEFT side, top, right of progress bar)
	-- No % symbol - just the number
	-- ========================================
	local score_x = LEFT_MARGIN + BAR_WIDTH + 12
	local score_y = TOP_MARGIN

	t[#t+1] = LoadFont("Wendy/_wendy monospace numbers")..{
		Name="CRTScore_"..pn,
		Text="0.00",
		InitCommand=function(self)
			self:xy(score_x, score_y)
				:zoom(0.4)
				:horizalign(left)
				:diffuse(pcolor)
				:shadowlength(1)
		end,
		JudgmentMessageCommand=function(self)
			local dance_points = pss:GetPercentDancePoints()
			local percent = string.format("%.2f", dance_points * 100)
			self:settext(percent)
		end,
	}

end

-- ========================================
-- SONG PROGRESS BAR (LEFT side, vertical, below score - symmetrical with lifebar)
-- ========================================
local progress_x = LEFT_MARGIN + BAR_WIDTH/2
local progress_y = SCREEN_CENTER_Y

t[#t+1] = Def.ActorFrame{
	Name="CRTProgressBar",
	InitCommand=function(self)
		self:xy(progress_x, progress_y)
	end,
	OnCommand=function(self)
		local song = GAMESTATE:GetCurrentSong()
		local songLen = song and song:GetLastSecond() or 100
		local fill = self:GetChild("ProgressFill")
		local barHeight = 200

		self:SetUpdateFunction(function(af)
			local curTime = GAMESTATE:GetSongPosition():GetMusicSeconds()
			if curTime < 0 then curTime = 0 end
			local pct = curTime / songLen
			if pct > 1 then pct = 1 end
			fill:zoomy(pct * barHeight)
		end)
	end,

	-- Frame border
	Def.Quad{ InitCommand=function(self) self:zoomto(BAR_WIDTH+4, BAR_HEIGHT+4):diffuse(1,1,1,1) end },
	-- Background
	Def.Quad{ InitCommand=function(self) self:zoomto(BAR_WIDTH, BAR_HEIGHT):diffuse(0,0,0,1) end },

	-- Progress fill (vertical - fills from bottom to top)
	Def.Quad{
		Name="ProgressFill",
		InitCommand=function(self)
			self:zoomto(BAR_WIDTH, 0)
				:diffuse(color("0.3,0.7,1.0,1"))
				:vertalign(bottom)
				:y(BAR_HEIGHT/2)
		end,
	},
}

return t
