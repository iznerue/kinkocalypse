require("Kinkocalypse/Data/TimedActions");
require("TimedActions/ISBaseTimedAction");
require("TimedActions/ISTimedActionQueue");

Kinkocalypse = Kinkocalypse or {};
Kinkocalypse.Hooks = Kinkocalypse.Hooks or {};
Kinkocalypse.Hooks.ISTimedActionQueue = Kinkocalypse.Hooks.ISTimedActionQueue or {};
Kinkocalypse.Hooks.ISBaseTimedAction = Kinkocalypse.Hooks.ISBaseTimedAction or {};

Kinkocalypse.Hooks.ISTimedActionQueue.addToQueueOriginal = ISTimedActionQueue.addToQueue;
Kinkocalypse.Hooks.ISTimedActionQueue.addOriginal = ISTimedActionQueue.add;
Kinkocalypse.Hooks.ISTimedActionQueue.addAfterOriginal = ISTimedActionQueue.addAfter;

function Kinkocalypse.Hooks.ISBaseTimedAction.adjustMaxTime(self, maxTime)
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
	
	maxTime = Kinkocalypse.TimedActionsMeta["ISBaseTimedAction"].OriginalHandlers.adjustMaxTime(self, maxTime) or maxTime;
	if maxTime and self.kinkData and self.actionKinkMeta and self.actionKinkMeta and self.actionKinkMeta.AllowModifyTime and maxTime ~= -1 then
		maxTime = maxTime * self.kinkData.CurrentActionSpeedMult;
		print("KinkDbg: TimedActionsApi.ISBaseTimedAction".." '"..self.Type.."' new action time: "..tostring(maxTime).." mult: "..tostring(self.kinkData.CurrentActionSpeedMult));
	end
	return maxTime;
end

function Kinkocalypse.Hooks.ISBaseTimedAction.create(self)
	Kinkocalypse.TimedActionsMeta["ISBaseTimedAction"].OriginalHandlers.create(self); -- recursion here. check!
	self.kinkData = self.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(self.character);
	self.actionKinkMeta = self.actionKinkMeta or Kinkocalypse.TimedActionsMeta[self.Type];
end

-- play with TimedActionQueue

function Kinkocalypse.Hooks.ISTimedActionQueue.addToQueue(self, action)
	if action then
		action.kinkData = action.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(action.character);
		action.actionKinkMeta = action.actionKinkMeta or Kinkocalypse.TimedActionsMeta[action.Type];
	end
	Kinkocalypse.Hooks.ISTimedActionQueue.addToQueueOriginal(self, action);
end

function Kinkocalypse.Hooks.ISTimedActionQueue.add(action)
	if action then
		action.kinkData = action.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(action.character);
		action.actionKinkMeta = action.actionKinkMeta or Kinkocalypse.TimedActionsMeta[action.Type];
	end
	return Kinkocalypse.Hooks.ISTimedActionQueue.addOriginal(action);
end

function Kinkocalypse.Hooks.ISTimedActionQueue.addAfter(previousAction, action)
	if action then
		action.kinkData = action.kinkData or Kinkocalypse.PlayerController.GetPlayerModData(action.character);
		action.actionKinkMeta = action.actionKinkMeta or Kinkocalypse.TimedActionsMeta[action.Type];
	end
	return Kinkocalypse.Hooks.ISTimedActionQueue.addAfterOriginal(previousAction, action);
end
