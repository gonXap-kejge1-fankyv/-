function [x_plot, t_plot] = get_display_wave(audioObj, tStart, tEnd, pixelWidth)
    % 分段波形显示，模拟 GUI 缩放显示
    seg = audioObj.rawData(floor(tStart*audioObj.fs)+1 : ceil(tEnd*audioObj.fs));
    N = length(seg);
    factor = max(floor(N / pixelWidth),1);
    x_plot = zeros(2, ceil(N/factor));
    for i = 1:size(x_plot,2)
        idx = (i-1)*factor + (1:factor);
        idx(idx>N) = [];
        x_plot(1,i) = min(seg(idx));
        x_plot(2,i) = max(seg(idx));
    end
    t_plot = linspace(tStart, tEnd, size(x_plot,2));
end