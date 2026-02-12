f = 5;
time = 5;
t_dots = linspace(0, time, 10000);
y = cos(6*pi*f*t_dots) + sin(4*pi*f*t_dots) + sin(10*t_dots);

figure;
plot(t_dots, y);
grid on;
title('сигнал уравнения');

f_max = max([3*f, 2*f, 10/(2*pi)]);
fprintf('Max f: %.2f Гц\n', f_max);

f_min = min([3*f, 2*f, 10/(2*pi)]);
fs = 2 * f_max;
fprintf('Min f: %.2f Гц\n', f_min);

% Исходная оцифровка (fs)
T = 1;
N = round(fs * T);
t = linspace(0, T, N);
signal_array = cos(6 * pi * f * t) + sin(4 * pi * f * t) + sin(10 * t);

% Новая оцифровка (fs_mult = 4*fs)
fs_mult = 4 * fs;
N_mult = round(fs_mult * T);
t_mult = linspace(0, T, N_mult);
signal_array_mult = cos(6 * pi * f * t_mult) + sin(4 * pi * f * t_mult) + sin(10 * t_mult);

% Графики оцифрованных сигналов (рядом)
figure;
subplot(1, 2, 1);
plot(t, signal_array, '-o', 'LineWidth', 1, 'MarkerSize', 4);
grid on;
title('оцифрованный сигнал (fs)');
xlabel('Время, с');
ylabel('Амплитуда');

subplot(1, 2, 2);
plot(t_mult, signal_array_mult, '-o', 'LineWidth', 1, 'MarkerSize', 4);
grid on;
title('оцифрованный сигнал (fs*4)');
xlabel('Время, с');
ylabel('Амплитуда');

% DFT и спектр для исходного сигнала
Y = fft(signal_array);
freq = (0:N-1) * (fs / N);
P2 = abs(Y / N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2 * P1(2:end-1);
f2 = freq(1:N/2+1);

% DFT и спектр для сигнала х4
Y_mult = fft(signal_array_mult);
freq_mult = (0:N_mult-1) * (fs_mult / N_mult);
P2_mult = abs(Y_mult / N_mult);
P1_mult = P2_mult(1:N_mult/2+1);
P1_mult(2:end-1) = 2 * P1_mult(2:end-1);
f_mult = freq_mult(1:N_mult/2+1);

% Графики спектров (рядом)
figure;
subplot(1, 2, 1);
plot(f2, P1);
grid on;
title('Амплитудный спектр (fs)');
xlabel('Частота, Гц');
ylabel('Амплитуда');

subplot(1, 2, 2);
plot(f_mult, P1_mult);
grid on;
title('Амплитудный спектр (fs*4)');
xlabel('Частота, Гц');
ylabel('Амплитуда');

% Ширина спектра (одинакова для обоих)
BW = f_max - f_min;
fprintf('Ширина спектра: %.2f Гц\n', BW);

% Память
memory_bytes = numel(signal_array);
memory_bytes_mult = numel(signal_array_mult) * 8;
fprintf('Память (fs): %d байт\n', memory_bytes);
fprintf('Память (fs*4): %d байт\n', memory_bytes_mult);

% Восстановление сигналов
t_fine = linspace(0, T, 10000);
y_original = cos(6 * pi * f * t_fine) + sin(4 * pi * f * t_fine) + sin(10 * t_fine);
y_restored = interp1(t, signal_array, t_fine, 'linear');
y_restored_mult = interp1(t_mult, signal_array_mult, t_fine, 'linear');

% Графики сравнения сигналов
figure;
subplot(1, 2, 1);
plot(t_fine, y_original, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Оригинал');
hold on;
plot(t_fine, y_restored, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Восстановленный');
plot(t, signal_array, 'go', 'MarkerSize', 6, 'DisplayName', 'Отсчёты');
hold off;
grid on;
title('Сравнение сигналов (fs)');
xlabel('Время, с');
ylabel('Амплитуда');
legend;

subplot(1, 2, 2);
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

% Оценка сходства (MSE)
mse = mean((y_original - y_restored).^2);
mse_mult = mean((y_original - y_restored_mult).^2);
fprintf('MSE (fs): %.3f\n', mse);
if mse < 0.01
    fprintf('Сходство (fs): высокое\n');
elseif mse < 0.1
    fprintf('Сходство (fs): среднее\n');
else
    fprintf('Сходство (fs): низкое\n');
end

fprintf('MSE (fs*4): %.3f\n', mse_mult);
if mse_mult < 0.01
    fprintf('Сходство (fs*4): высокое\n');
elseif mse_mult < 0.1
    fprintf('Сходство (fs*4): среднее\n');
else
    fprintf('Сходство (fs*4): низкое\n');
end