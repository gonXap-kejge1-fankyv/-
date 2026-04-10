function audioObj = load_audio(filePath)
    % 读取音频文件和元数据
    info = audioinfo(filePath);
    [data, fs] = audioread(filePath);  % 整段读取
    audioObj.path = filePath;
    audioObj.fs = fs;
    audioObj.numChannels = info.NumChannels;
    audioObj.duration = info.Duration;
    audioObj.rawData = data;
    audioObj.info = info;
end