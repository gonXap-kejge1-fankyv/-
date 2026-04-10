function y = filter_preemphasis(x, fs, cfg)
    y = x;
    % 高通滤波
    if strcmp(cfg.filterMode,'highpass')
        d = designfilt('highpassiir','FilterOrder',4, ...
                       'HalfPowerFrequency',cfg.hpCutoff,'SampleRate',fs);
        y = filtfilt(d, y);
    elseif strcmp(cfg.filterMode,'bandpass')
        d = designfilt('bandpassiir','FilterOrder',4, ...
                       'HalfPowerFrequency1',cfg.bpRange(1), ...
                       'HalfPowerFrequency2',cfg.bpRange(2),'SampleRate',fs);
        y = filtfilt(d, y);
    end
    % 预加重
    if cfg.preEmphasis
        y = filter([1 -cfg.preEmphasisAlpha], 1, y);
    end
end