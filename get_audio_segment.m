function seg = get_audio_segment(audioObj, tStart, tEnd)
    fs = audioObj.fs;
    startSample = max(1, floor(tStart*fs));
    endSample = min(length(audioObj.rawData), ceil(tEnd*fs));
    seg = audioObj.rawData(startSample:endSample);
end