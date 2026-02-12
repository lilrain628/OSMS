t = 0:0.001:1;
y = sin(10*pi*t + pi/2);

N = length(y);
Y = fft(y);
P2 = abs(Y/N);
P1 = P2(1:N/2+1);
P1(2:end-1) = 2*P1(2:end-1);
f = (0:(N/2)) * (1000/N);

figure;
plot(f, P1);
xlabel('Гц');
ylabel('А');
title('Спектр сигнала ');