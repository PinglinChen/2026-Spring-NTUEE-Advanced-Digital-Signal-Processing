function adsp_hw2(k) 
    N = 2*k + 1;
    N_F = 10000;

    x = linspace(0, 1, N+1);
    x = x(1:end-1);
    samples = zeros(size(x));
    samples(x > 0 & x <= 0.5) = -1i;
    samples(x > 0.5 & x <= 1) = 1i;

    samples(2)     = -0.9i;
    samples(k+1)   = -0.7i;
    samples(k+2)   =  0.7i;
    samples(2*k+1) =  0.9i;
    
    r_1 = ifft(samples);
    r_n = [r_1((N + 1) / 2 + 1:end), r_1(1:(N + 1) / 2)];

    R_F = zeros(1, N_F);
    F = linspace(0, 1, N_F+1);
    F = F(1:end-1);

    for i = 1:length(F)
        r = 0;
        for n = -k:k
            r = r + r_n(n + k + 1) * exp(-1i * 2 * pi * F(i) * n);
        end
        R_F(i) = imag(r);
    end

    figure;
    stem(-k:k, r_n, 'filled', 'LineWidth', 1.5);
    xlabel('n'); ylabel('r[n]');
    title('Impulse Response r[n]');
    legend('r[n]')
    grid on;
    
    figure;
    plot(F, R_F, 'LineWidth', 1.5);
    hold on
    hilbert_fun = @(x) (x==0)*0 + (x>0 & x<=0.5)*(-1i) + (x>0.5 & x<=1)*(1i);
    plot(F, imag(arrayfun(hilbert_fun, F)), 'LineWidth', 1.5);
    xlabel('Frequency');
    ylabel('R(F)');
    title('Frequency Response');
    legend('R(F)', 'H_d(F)', 'Location', 'northwest')
    grid on;
end
