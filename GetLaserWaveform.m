function LaserWaveform = GetLaserWaveform(SamplingRate)

global TaskParameters
global BpodSystem

if nargin<1
    SamplingRate = 10000; % in Hz <- max fs for laser is 30k but we use 10k so that it's easier to calculate the waveform
end

Amplitude = TaskParameters.GUI.LaserAmp;
StimulationFreq = TaskParameters.GUI.LaserStimFreq;
PulseDuration = TaskParameters.GUI.LaserPulseDuration_ms / 1000; % so that now it is all in second
TrainDuration = TaskParameters.GUI.LaserTrainDuration_ms / 1000;
RampDuration = TaskParameters.GUI.LaserRampDuration_ms;     % Ramp not implemented
SpecifiedPhase = TaskParameters.GUI.LaserTrainSpecifiedPhase;  %True-False   % Stimulate only in specific phase of WT
LaserTrainStart = TaskParameters.GUI.LaserTrainStart_s; %if RandomTrainStart=True, minimum number of s post trigger, where train can randomly start
LaserTrainEnd = TaskParameters.GUI.LaserTrainEnd_s; %if RandomTrainStart=True, maximum number of s post trigger, where train can randomly start

if strcmpi(TaskParameters.GUIMeta.LaserStimProtocol.String{TaskParameters.GUI.LaserStimProtocol}, 'Mainen') || TaskParameters.GUI.TonicProtocol
    % e.g. 1s train of 50Hz with pulse duration 10ms
    Period = 1/StimulationFreq; % Period = 1/50Hz = 0.02s
    t = 0:1/SamplingRate:TrainDuration; %  t = 0:0.0001:1s
    numPulses = floor(TrainDuration/Period);

    % Generate pulse train by setting the samples of each pulse directly
    % (pulstran evaluates every pulse over the whole time vector -> very slow for long trains)
    PulseOnsets = round((0:numPulses-1) * Period * SamplingRate) + 1; % sample index of each pulse onset
    PulseSamples = round(PulseDuration * SamplingRate); % number of samples per pulse
    LaserWaveform = zeros(numel(t), 1);
    for iPulse = 1:numPulses
        PulseEnd = min(PulseOnsets(iPulse) + PulseSamples - 1, numel(t));
        LaserWaveform(PulseOnsets(iPulse):PulseEnd) = Amplitude;
    end

elseif strcmpi(TaskParameters.GUIMeta.LaserStimProtocol.String{TaskParameters.GUI.LaserStimProtocol}, 'Doya') 
    t = 0:1/SamplingRate:TrainDuration;
    LaserWaveform = ones(length(t), 1) * Amplitude;  % in Doya condition, laser is continuously on
end

if SpecifiedPhase
    TimeMask = (t >= LaserTrainStart) & (t <= LaserTrainEnd);
    TimeMask = TimeMask(:);
    LaserWaveform(~TimeMask) = 0;
end

LaserWaveform = repmat(LaserWaveform, 5, 1); % <- make 5 copies in rows
LaserWaveform = reshape(LaserWaveform, 1, []); % <- reshape it so that now one step becomes five steps

end
