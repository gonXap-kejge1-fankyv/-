function procObj = preprocess_audio(audioObj, cfg)
    % 通道 + 重采样
    x = channel_resample(audioObj.rawData, audioObj.fs, cfg.targetFs, cfg.channelMode);
    % 去直流 + 归一化
    x = dc_normalize(x, cfg.normalizeMode);
    % 滤波 + 预加重
    x = filter_preemphasis(x, cfg.targetFs, cfg);
    % 输出处理对象
    procObj = audioObj;
    procObj.procData = x;
    procObj.procFs = cfg.targetFs;
end