function adsp_project()
    %% 1. Read the input image
    [file, path] = uigetfile({'*.jpg;*.png;*.bmp', 'Select an Image'});
    if isequal(file, 0); return; end
    img = imread(fullfile(path, file));
    if size(img, 3) == 3, img = rgb2gray(img); end
    img = double(img);

    %% 2. Calculate size and Padding
    [rows, cols] = size(img);
    pad_rows = ceil(rows/8)*8;
    pad_cols = ceil(cols/8)*8;
    img_padded = padarray(img, [pad_rows-rows, pad_cols-cols], 'post');
    
    output_img = zeros(size(img_padded));

    %% 3. Divide into 8x8 blocks & Process
    fprintf('Processing blocks using Vedic FFT/IFFT...\n');
    [X, Y] = meshgrid(1:8, 1:8);
    D = sqrt((X-4.5).^2 + (Y-4.5).^2);
    
    sigma = 1.5; 
    H_highpass = 1 - exp(-(D.^2) / (2*sigma^2)); 
    
    A = 1.18; 
    k = 0.6;
    H = A + k * H_highpass;
    
    for i = 1:8:pad_rows
        for j = 1:8:pad_cols
            block = img_padded(i:i+7, j:j+7);
            
            block_fft = vedic_fft2d(block);
            
            block_fft_shifted = fftshift(block_fft);
            block_enhanced = block_fft_shifted .* H;
            block_ifft_input = ifftshift(block_enhanced);
            
            block_ifft = vedic_ifft2d(block_ifft_input);
            
            output_img(i:i+7, j:j+7) = real(block_ifft);
        end
    end

    %% 9. Filtered output image (Final Display)
    final_img = uint8(output_img(1:rows, 1:cols));
    
    figure;
    subplot(1,2,1); imshow(uint8(img)); title('Original Image');
    subplot(1,2,2); imshow(final_img); title('Vedic FFT-IFFT Reconstructed');

    %% 10. Quality metrics
    diff = double(img) - double(output_img(1:rows, 1:cols));
    mse = mean(diff.^2, 'all'); 
    
    psnr_val = 10 * log10(255^2 / mse);
    fprintf('Reconstruction PSNR: %.2f dB\n', psnr_val);
end

%% --- Vedic 2D FFT / IFFT Logic ---

function out = vedic_fft2d(block)
    temp = zeros(8,8);
    for r = 1:8
        temp(r,:) = vedic_fft_radix2(block(r,:));
    end
    out = zeros(8,8);
    for c = 1:8
        out(:,c) = vedic_fft_radix2(temp(:,c).').';
    end
end

function out = vedic_ifft2d(block_fft)
    X_conj = conj(block_fft);
    temp_fft = vedic_fft2d(X_conj);
    out = conj(temp_fft) / 64;
end

function X = vedic_fft_radix2(x)
    N = length(x);
    if N <= 1, X = x; return; end
    
    even = vedic_fft_radix2(x(1:2:end));
    odd  = vedic_fft_radix2(x(2:2:end));
    
    X = zeros(1, N);
    for k = 1:N/2
        W_re = cos(-2 * pi * (k-1) / N);
        W_im = sin(-2 * pi * (k-1) / N);
        
        ac = vedic_multiply_sim(real(odd(k)), W_re);
        bd = vedic_multiply_sim(imag(odd(k)), W_im);
        ad = vedic_multiply_sim(real(odd(k)), W_im);
        bc = vedic_multiply_sim(imag(odd(k)), W_re);
        
        v_mult = (ac - bd) + 1i*(ad + bc);
        
        X(k) = even(k) + v_mult;
        X(k + N/2) = even(k) - v_mult;
    end
end

%% --- Core Vedic Multiplier Simulation (Urdhva Tiryakbhyam) ---

function result = vedic_multiply_sim(a, b)
    scale = 512; 
    A = round(a * scale);
    B = round(b * scale);
    
    sign_bit = sign(A) * sign(B);
    A = abs(A); B = abs(B);
    
    res_raw = vedic_logic_core(uint32(A), uint32(B));
    
    result = double(res_raw) / (scale^2) * sign_bit;
end

function p = vedic_logic_core(a, b)
    if a < 4 && b < 4
        p = a * b;
    else
        n = 8;
        aH = bitshift(a, -n); aL = bitand(a, 2^n-1);
        bH = bitshift(b, -n); bL = bitand(b, 2^n-1);
        
        temp1 = aH * bH;
        temp2 = aH * bL;
        temp3 = aL * bH;
        temp4 = aL * bL;
        
        p = bitshift(temp1, 2*n) + bitshift(temp2 + temp3, n) + temp4;
    end
end