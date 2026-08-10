function [Fx, Fy] = fftreal(x, y)
    N = length(x);
    
    z = x + 1i*y;
    
    Z = fft(z);
    
    Fx = zeros(1, N);
    Fy = zeros(1, N);
    
    for k = 1:N
        k2 = mod(N - k + 1, N) + 1;
        Fx(k) = (Z(k) + conj(Z(k2))) / 2;
        Fy(k) = (Z(k) - conj(Z(k2))) / (2i);
    end
end

N = 8;
x = [1 2 3 4 5 6 7 8];
y = [0 1 0 -1 0 1 0 -1];

[Fx, Fy] = fftreal(x, y);

fprintf('Signal length N: %d\n', N);

disp('Signal x:');
disp(x);

disp('Signal y:');
disp(y);

disp('FFT of x:');
disp(Fx);

disp('FFT of y:');
disp(Fy);
