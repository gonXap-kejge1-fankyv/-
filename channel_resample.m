function x_proc = channel_resample(x, fs, targetFs, channelMode)
    % 通道处理
    if size(x,2) == 2
        switch channelMode
            case 'left'
                x_mono = x(:,1);
            case 'right'
                x_mono = x(:,2);
            case 'mean'
                x_mono = mean(x,2);
        end
    else
        x_mono = x;
    end
    % 重采样
    if fs ~= targetFs
        x_proc = resample(x_mono, targetFs, fs);
    else
        x_proc = x_mono;
    end
end