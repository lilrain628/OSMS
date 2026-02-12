[y, Fs] = audioread('zvukWAV.wav');
t = (0:length(y)-1)/Fs; 
figure;
plot(t, y);
xlabel('Время (с)'); ylabel('Амплитуда'); title('Оригинальный сигнал');

N = length(y);
duration = N / Fs; 
Fs_calculated = N/duration;
fprintf('Вычисленная Fs: %.2f Гц, Fs из audioread: %.2f Гц\n', Fs_calculated, Fs);

y_down = downsample(y, 10);
zvuk=audioplayer(y_down,Fs/3);
play(zvuk);
figure;
plot(y_down);
xlabel('Время (с)'); ylabel('Амплитуда'); title('Прореженный сигнал');

y_fft = fft(y); 
y_down_fft = fft(y_down); 

N = length(y);
f = (0:N-1) * (Fs/N);
Y_mag = abs(y_fft/N);
Y_mag = Y_mag(1:floor(N/2)+1);
f_onesided = f(1:floor(N/2)+1);

N_down = length(y_down);
f_down = (0:N_down-1) * ((Fs/10)/N_down);
Y_down_mag = abs(y_down_fft/N_down);
Y_down_mag = Y_down_mag(1:floor(N_down/2)+1);
f_down_onesided = f_down(1:floor(N_down/2)+1);

figure;
subplot(2, 1, 1);
semilogx(f_onesided, Y_mag); 
xlabel('f, Hz'); 
ylabel('Амплитуда'); 
title('Спектр оригинальный сигнал'); 
grid on; 

subplot(2, 1, 2);
semilogx(f_down_onesided, Y_down_mag); 
xlabel('f, Hz'); 
ylabel('Амплитуда'); 
title('спектр прореженный'); 
grid on; 

y_norm = y / max(abs(y));
bits = [3, 4, 5, 6];
quant_error = zeros(1, length(bits));

Y_orig = fft(y);
Y_orig_mag = abs(Y_orig/N);
Y_orig_mag = Y_orig_mag(1:floor(N/2)+1);
figure;
for i = 1:length(bits)
    n = bits(i);
    levels = 2^n - 1;
    y_q = round(y_norm * levels) / levels;
    
    quant_error(i) = mean(abs(y_norm - y_q));
    fprintf('Средняя ошибка квантования (%d бит): %.4f\n', n, quant_error(i));
    
    Y_q = fft(y_q);
    Y_q_mag = abs(Y_q/N);
    Y_q_mag = Y_q_mag(1:floor(N/2)+1);
    
    subplot(2, 2, i);
    plot(f_onesided, Y_q_mag);
    xlabel('Частота (Гц)'); ylabel('Амплитуда');
    title(['Спектр, АЦП ', num2str(n), ' бит']);
end

%Срав спектров
figure;
plot(f_onesided, Y_orig_mag, 'b', 'LineWidth', 2, 'DisplayName', 'Оригинал');
hold on;
for i = 1:length(bits)
    n = bits(i);
    levels = 2^n - 1;
    y_q = round(y_norm * levels) / levels;
    Y_q = fft(y_q);
    Y_q_mag = abs(Y_q/N);
    Y_q_mag = Y_q_mag(1:floor(N/2)+1);
    plot(f_onesided, Y_q_mag, 'DisplayName', [num2str(n), ' бит']);
end
legend;
xlabel('Частота (Гц)'); ylabel('Амплитуда'); title('Сравнение спектров');
grid on;