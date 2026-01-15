function voiceGUI()
% voiceGUI  Advanced Voice Modulation GUI
% Features:
% - Record voice
% - Select effects (Pitch, Time Stretch, Echo, Robotize, Formant)
% - Adjust sliders for pitch, echo, speed
% - Play original & modified audio
% - Live spectrogram visualization
% - Save audio

    % --------------------
    % GUI Figure
    % --------------------
    fig = figure('Name','Voice Modulation GUI','Position',[100 100 900 600]);

    % Axes for waveform
    axWave = axes('Parent',fig,'Position',[0.05 0.55 0.9 0.35]);
    title(axWave,'Waveform');
    xlabel(axWave,'Time (s)');
    ylabel(axWave,'Amplitude');

    % Axes for spectrogram
    axSpec = axes('Parent',fig,'Position',[0.05 0.05 0.9 0.4]);
    title(axSpec,'Spectrogram');

    % --------------------
    % UI Controls
    % --------------------
    uicontrol(fig,'Style','text','Position',[20 530 100 20],'String','Effect:');
    popupEffect = uicontrol(fig,'Style','popupmenu','Position',[120 530 150 25],...
        'String',{'Pitch','Time Stretch','Echo','Robotize','Formant'});

    uicontrol(fig,'Style','text','Position',[300 530 100 20],'String','Pitch Factor:');
    sliderPitch = uicontrol(fig,'Style','slider','Position',[400 530 150 25],...
        'Min',0.5,'Max',3,'Value',1,'SliderStep',[0.01 0.1]);

    uicontrol(fig,'Style','text','Position',[580 530 100 20],'String','Time Stretch:');
    sliderTime = uicontrol(fig,'Style','slider','Position',[680 530 150 25],...
        'Min',0.5,'Max',2,'Value',1,'SliderStep',[0.01 0.1]);

    uicontrol(fig,'Style','text','Position',[20 500 100 20],'String','Echo Delay (s):');
    sliderEchoDelay = uicontrol(fig,'Style','slider','Position',[120 500 150 25],...
        'Min',0,'Max',1,'Value',0.3,'SliderStep',[0.01 0.1]);

    uicontrol(fig,'Style','text','Position',[300 500 100 20],'String','Echo Decay:');
    sliderEchoDecay = uicontrol(fig,'Style','slider','Position',[400 500 150 25],...
        'Min',0,'Max',1,'Value',0.5,'SliderStep',[0.01 0.1]);

    uicontrol(fig,'Style','text','Position',[580 500 100 20],'String','Formant Factor:');
    sliderFormant = uicontrol(fig,'Style','slider','Position',[680 500 150 25],...
        'Min',0.5,'Max',2,'Value',1,'SliderStep',[0.01 0.1]);

    btnRecord = uicontrol(fig,'Style','pushbutton','Position',[20 460 100 30],...
        'String','Record','Callback',@recordCallback);

    btnPlayOriginal = uicontrol(fig,'Style','pushbutton','Position',[140 460 100 30],...
        'String','Play Original','Callback',@playOriginalCallback);

    btnPlayModified = uicontrol(fig,'Style','pushbutton','Position',[260 460 100 30],...
        'String','Play Modified','Callback',@playModifiedCallback);

    btnApply = uicontrol(fig,'Style','pushbutton','Position',[380 460 100 30],...
        'String','Apply Effect','Callback',@applyEffectCallback);

    btnSave = uicontrol(fig,'Style','pushbutton','Position',[500 460 100 30],...
        'String','Save','Callback',@saveCallback);

    % --------------------
    % Variables
    % --------------------
    fs = 16000;
    duration = 5;
    y_original = [];
    y_modified = [];

    % --------------------
    % Callback Functions
    % --------------------
    function recordCallback(~,~)
        % Live recording with spectrogram
        y_original = liveSpectrogram(fs, duration);
        plot(axWave,(0:length(y_original)-1)/fs,y_original);
        title(axWave,'Original Waveform');
        plotSpectrogram(y_original, fs, 'Original');
    end

    function playOriginalCallback(~,~)
        if ~isempty(y_original)
            sound(y_original, fs);
        else
            errordlg('No recording yet!');
        end
    end

    function playModifiedCallback(~,~)
        if ~isempty(y_modified)
            sound(y_modified, fs);
        else
            errordlg('No modified audio yet!');
        end
    end

    function applyEffectCallback(~,~)
        if isempty(y_original)
            errordlg('No recording yet!');
            return;
        end

        effectChoice = popupEffect.Value;
        pitchF = sliderPitch.Value;
        timeF = sliderTime.Value;
        echoD = sliderEchoDelay.Value;
        echoC = sliderEchoDecay.Value;
        formF = sliderFormant.Value;

        y_clean = noiseReduction(y_original, fs);

        switch effectChoice
            case 1 % Pitch
                y_modified = pitchShift(y_clean, fs, pitchF);
            case 2 % Time Stretch
                y_modified = timeStretch(y_clean, timeF);
            case 3 % Echo
                y_modified = addEcho(y_clean, fs, echoD, echoC);
            case 4 % Robotize
                y_modified = robotize(y_clean, fs);
            case 5 % Formant
                y_modified = formantShift(y_clean, fs, formF);
            otherwise
                y_modified = y_clean;
        end

        plot(axWave,(0:length(y_modified)-1)/fs,y_modified);
        title(axWave,'Modified Waveform');
        plotSpectrogram(y_modified, fs, 'Modified');
        msgbox('Effect Applied!');
    end

    function saveCallback(~,~)
        if isempty(y_modified)
            errordlg('No modified audio to save!');
            return;
        end
        [file,path] = uiputfile('*.wav','Save Modified Audio');
        if isequal(file,0)
            return;
        end
        saveAudio(y_modified, fs, fullfile(path,file));
    end

end
