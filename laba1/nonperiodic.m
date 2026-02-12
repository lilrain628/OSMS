function show_rectangular_aperiodic()
    Fs = 1000;
    t = -1:1/Fs:1;
    widths = [0.1, 0.5, 0.7];
    
    figure;
    for i = 1:3
        width = widths(i);
        signal = rectangularPulse(-width/2, width/2, t);
        
        subplot(3,2,2*i-1);
        plot(t, signal, 'b', 'LineWidth', 2);
        title(['Длительность = ', num2str(width)]);
        Y = fft(signal);
        f = (-length(Y)/2:length(Y)/2-1)*Fs/length(Y);
        Y_shifted = fftshift(Y);
        
        subplot(3,2,2*i);
        plot(f, abs(Y_shifted), 'r', 'LineWidth', 2);
        title('Спектр (непрерывный)');
        xlabel('Частота (Гц)');
        xlim([-50 50]);
    end
end