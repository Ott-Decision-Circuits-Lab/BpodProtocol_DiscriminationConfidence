function LoadTrialDependentLaserWaveform(Player, iTrial)

global BpodSystem
global TaskParameters

persistent LastLaserParams

if ~BpodSystem.EmulatorMode

    % waveform only depends on GUI parameters -> skip upload if nothing changed since last upload
    GUI = TaskParameters.GUI;
    GUINames = fieldnames(GUI);
    LaserFields = GUINames(startsWith(GUINames, 'Laser') | strcmp(GUINames, 'TonicProtocol'));
    LaserParams = [{Player.SamplingRate}; cellfun(@(f) GUI.(f), LaserFields, 'UniformOutput', false)];
    if iTrial > 1 && isequal(LaserParams, LastLaserParams)
        return
    end

    % load Laser waveforms
    fs = Player.SamplingRate;
  
    if strcmpi(TaskParameters.GUIMeta.LaserColor.String{TaskParameters.GUI.LaserColor}, 'blue')
        LaserWaveform = GetLaserWaveform(fs);
        LaserWaveformIndex = 8;
        Player.loadWaveform(LaserWaveformIndex, LaserWaveform);
    elseif strcmpi(TaskParameters.GUIMeta.LaserColor.String{TaskParameters.GUI.LaserColor}, 'red')
        LaserWaveform = GetLaserWaveform(fs);
        LaserWaveformIndex = 9;
        Player.loadWaveform(LaserWaveformIndex, LaserWaveform);
    end

    StopWaveform = 0;
    StopWaveformIndex = 10;
    Player.loadWaveform(StopWaveformIndex, StopWaveform);

    LastLaserParams = LaserParams;
end

end %LoadTrialDependentLaserWaveform()