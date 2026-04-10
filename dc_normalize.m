function x_norm = dc_normalize(x, mode)
    % 去直流
    x_dc = x - mean(x);
    % 幅值归一化
    switch mode
        case 'peak'
            x_norm = x_dc / max(abs(x_dc) + eps);
        case 'rms'
            targetRMS = 0.1;  % 示例值
            rmsVal = sqrt(mean(x_dc.^2));
            x_norm = x_dc * (targetRMS / (rmsVal + eps));
        otherwise
            x_norm = x_dc;
    end
end