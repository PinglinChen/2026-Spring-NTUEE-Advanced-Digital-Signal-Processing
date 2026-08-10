function adsp_hw1()
    N = 21;
    k = (N - 1)/2;
    delta = 0.0001;
    
    A = zeros(12,12);
    S = zeros(12,1);
    
    F = [0; 0.05; 0.10; 0.13; 0.16; 0.23; 0.26; 0.29; 0.35; 0.4; 0.45; 0.5];
    H = F <= 0.175;

    f = 0:delta:0.5;
    Hd = f <= 0.175;

    W1 = 1.0*(f <= 0.175);
    W2 = 0.5*(f >= 0.225);
    W = W1+W2;
    n = 0;
    
    E1 = 99;
    E0 = 5;
    while((E1-E0 > delta) || (E1-E0 < 0))
        for i = 1:1:12
            for j = 1:1:11
                A(i,j) = cos(2*pi*(j-1)*F(i));
            end
            A(i,12)=(-1)^(i-1)*1/Wf(F(i));
        end
        S = A^(-1)*H;

        RF = 0;
        for i = 1:11
            RF = RF + S(i)*cos(2*(i-1)*pi*f);
        end
        err = (RF-Hd).*W;

        q = 2;
        F_candidates = zeros(length(f),1);
        F_candidates(1) = 0;
        for i = 2:length(f)-1
            if(err(i) > err(i-1) && err(i) > err(i+1))
                F_candidates(q) = f(i);
                q = q+1;
            elseif(err(i) < err(i-1) && err(i) < err(i+1))
                F_candidates(q) = f(i);
                q = q+1;
            end
        end
        F_candidates(q) = 0.5;
        F_candidates = F_candidates(1:q);
        F_candidates = sort(F_candidates);
        
        E1 = E0;
        n = n+1;
        
        err_candidates = interp1(f, err, F_candidates);
        
        if length(F_candidates) > (k+2)
            [~, idx] = sort(abs(err_candidates), 'descend');
            F_new = sort(F_candidates(idx(1:k+2)));
        else
            F_new = F_candidates;
        end
        
        err_F = interp1(f, err, F_new);
        E0 = max(abs(err_F))
        
        F = F_new(:);
    end
    
    h(k+1) = S(0+1);
    for i = 1:k
        h(k+i+1) = S(i+1)/2;
        h(k-i+1) = S(i+1)/2;
    end
    
    subplot(211)
    plot(f, RF,'k',f ,Hd,'b')
    title('Frequency Response');
    xlabel('frequency(Hz)');
    x = 0:1:20;
    
    subplot(212)
    stem(x,h)
    title('Impulse Response');
    xlabel('time');
    xlim([-1 21])
end

function w = Wf(F)
    if F <= 0.175
        w = 1;
    else
        w = 0;
    end
    if F >= 0.225
        w = 0.5;
    end
end