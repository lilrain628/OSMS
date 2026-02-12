t=[0:100-1]/100;

f1=10;
f2=f1+4;
f3=f1*2+1;

s1= cos(2*pi*f1*t);
s2= cos(2*pi*f2*t);
s3= cos(2*pi*f3*t);
a=5*s1+4*s2+2*s3;
b=3*s1+s3;

corrs1_a=sum(s1.*a);
corrs1_b=sum(s1.*b);
corrs1a_norm = corrs1_a/sqrt(sum(s1.^2)*sum(a.^2));
corrs1b_norm = corrs1_b/sqrt(sum(s1.^2)*sum(b.^2));
fprintf("корреляция s1,a= %.3f\n", corrs1_a);
fprintf("норм.корреляция s1,a= %.3f\n\n", corrs1a_norm);
fprintf("Корреляция s1,b= %.3f\n", corrs1_b);
fprintf("Норм.корреляция s1,b= %.3f\n\n", corrs1b_norm);

a = [0.3 0.2 -0.1 4.2 -2 1.5 0];
b = [0.3 4 -2.2 1.6 0.1 0.1 0.2];
figure;
subplot(2,1,1);
stem(a, 'filled');
title('Массив a');
subplot(2,1,2);
stem(b, 'filled');
title('Массив b');
corr_ab = sum(a .* b);
fprintf('Взаимная корреляция a и b = %.3f\n', corr_ab);

N = length(a);
corr_znach = zeros(1, N);
for k = 0:N-1
    b_sdvig = circshift(b, k);   
    corr_znach(k+1) = sum(a.*b_sdvig);
    fprintf("%d\t%.3f\n", k, corr_znach(k+1));
end
[max_corr, best_sdvig] = max(corr_znach);
fprintf("Максимальная корреляция %.3f, сдвиг %d\n",max_corr,best_sdvig-1);
figure;
stem(0:N-1, corr_znach, 'filled');
title('[ависимость корреляции от величины сдвига');
xlabel('cдвиг');
ylabel('корреляция');
grid on;
b_best = circshift(b, best_sdvig-1);
figure;
subplot(2,1,1);
stem(a, 'filled');
title('сигнал a');
subplot(2,1,2);
stem(b_best, 'filled');
title(['сигнал b со сдвигом ', num2str(best_sdvig-1)]);
%сравнить занчения работы с xcorr
[c_xcorr, lags] = xcorr(a, b);  
[max_x, idx_x] = max(c_xcorr);   
best_lag_xcorr = lags(idx_x); 
for i = 1:length(lags)
    fprintf("Сдвиг %3d : %.3f\n", lags(i), c_xcorr(i));
end

fprintf(" xcorr  %.3f\n", max_x);
fprintf("Сдвиг %d\n", best_lag_xcorr);

figure;
stem(lags, c_xcorr, 'filled');
title('xcorr(a,b)');
xlabel('Сдвиг');
ylabel('Корреляция');
grid on;

