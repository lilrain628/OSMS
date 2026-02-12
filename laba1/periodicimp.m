function show_rectangular_periodic()
    Fs = 1000; 
    T = 2;   
    t = 0:1/Fs:3*T;
    
    duties = [0.2, 0.5, 0.8];
    
    figure;
    for i = 1:3
        duty = duties(i);
        signal = zeros(size(t));
        for j = 1:length(t)
            phase = mod(t(j), T) / T; 
            if phase < duty
                signal(j) = 1;
            else
                signal(j) = -1;
            end
        end
        
        subplot(3, 2, 2*i-1);
        plot(t, signal, 'b', 'LineWidth', 2);
        title(['Скважность = ', num2str(duty), ', Период = ', num2str(T), ' с']);
        ylim([-1.5 1.5]);
        xlabel('Время (с)');
        ylabel('Амплитуда');
        grid on;
        
       
        one_period = signal(1:round(T*Fs));
        Y = fft(one_period);
        L = length(one_period);
        f = (0:L-1)*Fs/L;
        
        subplot(3, 2, 2*i);
        plot(f(1:min(50,L/2)), abs(Y(1:min(50,L/2))), 'r-', 'LineWidth', 2);
        title(['Спектр, скважность = ', num2str(duty)]);
        xlabel('Частота (Гц)');
        ylabel('|X(f)|');
        grid on;
    end
    
    sgtitle('Периодические прямоугольные сигналы и их спектры');
end