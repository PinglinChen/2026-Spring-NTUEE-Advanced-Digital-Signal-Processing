function ssim_val = SSIM(A, B, c1, c2)
    A = double(A);
    B = double(B);

    muA = mean(A(:));
    muB = mean(B(:));

    sigmaA2 = var(A(:));
    sigmaB2 = var(B(:));

    C = cov([A(:) B(:)]);
    sigmaAB = C(1,2);

    numerator = (2 * muA * muB + c1) * (2 * sigmaAB + c2);
    denominator = (muA^2 + muB^2 + c1) * (sigmaA2 + sigmaB2 + c2);

    ssim_val = numerator / denominator;
end

[file1, path1] = uigetfile({'*.jpg;*.png;*.bmp', 'Select Image A'});
if isequal(file1, 0); return; end
A = imread(fullfile(path1, file1));
disp(['Image A selected: ', fullfile(path1, file1)]);

[file2, path2] = uigetfile({'*.jpg;*.png;*.bmp', 'Select Image B'});
if isequal(file2, 0); return; end
B = imread(fullfile(path2, file2));
disp(['Image B selected: ', fullfile(path2, file2)]);

if ~isequal(size(A), size(B))
    B = imresize(B, [size(A,1), size(A,2)]);
end

if size(A,3) == 3, A = rgb2gray(A); end
if size(B,3) == 3, B = rgb2gray(B); end

c1 = 255^(-0.5);
c2 = 255^(-0.5);

ssim_value = SSIM(A, B, c1, c2);
disp(['SSIM value: ', num2str(ssim_value)]);

figure;
subplot(1,2,1);
imshow(A);
title('Image A');

subplot(1,2,2);
imshow(B);
title('Image B');

sgtitle(['SSIM = ', num2str(ssim_value)]);
