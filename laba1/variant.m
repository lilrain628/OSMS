f = 5;
time=2;
step = 0.001;
t_dots=0 : step : 2;
y=cos(6*pi*f*t_dots)+sin(4*pi*f*t_dots)+sin(10*t_dots);
%sound(y,44100);
figure(1);
plot(t_dots,y);
grid on;
title('сигнал уравнения');

f_max = max([3*f, 2*f, 10/(2*pi)]);
fprintf('Max f: %.2f Гц\n', f_max);

f_min=min([3*f, 2*f, 10/(2*pi)]);
fs=2*f_max; % частота дискретизации
fprintf('Min f: %.2f Гц\n',f_min);

T=2;

Fs=fs*2;
t=0:1/Fs:2;
signal_array=cos(6*pi*f*t)+sin(4*pi*f*t)+sin(10*t);
figure(2);
plot(t,signal_array);
grid on;
title('оцифрованный сигнал');
%Y=fft(signal_array);
Y=length(signal_array);
F=zeros(1,Y);
for x = 0:Y-1
    sum = 0;
    for n = 0:Y-1
        sum = sum + signal_array(n+1) * exp(-1j * 2 * pi * x * n / Y);
    end
    F(x+1)=sum;
end 
freq = (0:Y-1) * (fs / Y);

P2 = abs(F / Y);
P1 = P2(1:Y/2+1);
P1(2:end-1) = 2 * P1(2:end-1);
f2 = freq(1:Y/2+1);

figure(3);
plot(f2, P1);
xlabel('f, Гц');
ylabel('А');
grid on;
title('Спектральное предстваление сигнала');

BW = f_max - f_min;
fprintf('ширина спектра(BW): %.2f Гц\n', BW);

memory_bytes = numel(F)*8;
fprintf('память %d байт\n', memory_bytes);

t_fine = linspace(0, T, 10000);
y_original = cos(6 * pi * f .* t_fine) + sin(4 * pi * f .* t_fine) + sin(10 .* t_fine);
y_restored = zeros(size(t_fine));
for n = 1:length(signal_array)
    y_restored = y_restored + signal_array(n) * sinc(fs * (t_fine - t(n)));
end

figure(4);
plot(t_fine, y_original, 'b-', 'LineWidth', 1.5,'DisplayName','original');
hold on;
plot(t_fine, y_restored, 'r-', 'LineWidth', 1, 'DisplayName', 'recovery');
plot(t, signal_array, 'go', 'MarkerSize', 6, 'DisplayName', 'N');
hold off;
xlabel('t, с');
ylabel('А');
title('Сравнение сигналов');
legend;
grid on;

fs_mult=4*fs;
N_mult = round(fs_mult * T);
t_mult = linspace(0, T, N_mult);
signal_array_mult = cos(6 * pi * f * t_mult) + sin(4 * pi * f * t_mult) + sin(10 * t_mult);
figure(5);
plot(t_mult, signal_array_mult, '-o', 'LineWidth', 1, 'MarkerSize', 4);
grid on;
title('оцифрованный сигнал (fs*4)');
xlabel('Время, с');
ylabel('Амплитуда');

% 
Y_mult = fft(signal_array_mult);
freq_mult = (0:N_mult-1) * (fs_mult / N_mult);
P2_mult = abs(Y_mult / N_mult);
P1_mult = P2_mult(1:N_mult/2+1);
P1_mult(2:end-1) = 2 * P1_mult(2:end-1);
f_mult = freq_mult(1:N_mult/2+1);

figure(6);
plot(f_mult, P1_mult);
grid on;
title('Амплитудный спектр (fs*4)');
xlabel('Частота, Гц');
ylabel('Амплитуда');

memory_bytes_mult = numel(signal_array_mult) * 16;
fprintf('Память (fs*4): %d байт\n', memory_bytes_mult);

y_restored_mult = zeros(size(t_fine));
for n = 1:length(signal_array_mult)
    y_restored_mult = y_restored_mult + signal_array_mult(n) * sinc(fs_mult * (t_fine - t_mult(n)));
end

figure(7);
plot(t_fine, y_original, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Оригинал');
hold on;
plot(t_fine, y_restored_mult, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Восстановленный');
plot(t_mult, signal_array_mult, 'go', 'MarkerSize', 6, 'DisplayName', 'Отсчёты');
hold off;
grid on;
title('Сравнение сигналов (fs*4)');
xlabel('Время, с');
ylabel('Амплитуда');
legend;