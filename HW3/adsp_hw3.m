[file, path] = uigetfile({'*.jpg;*.png;*.bmp', 'Select an Image'});
if isequal(file, 0); return; end
A = imread(fullfile(path, file));
A = double(A);
[h,w,~] = size(A);

Y  = 0.299*A(:,:,1) + 0.587*A(:,:,2) + 0.114*A(:,:,3);
Cb = -0.168736*A(:,:,1) - 0.331264*A(:,:,2) + 0.5*A(:,:,3) + 128;
Cr =  0.5*A(:,:,1) - 0.418688*A(:,:,2) - 0.081312*A(:,:,3) + 128;

Cb_sub = Cb(1:2:end,1:2:end);
Cr_sub = Cr(1:2:end,1:2:end);

Cb_rec = kron(Cb_sub, ones(2));
Cr_rec = kron(Cr_sub, ones(2));

Cb_rec = Cb_rec(1:h,1:w);
Cr_rec = Cr_rec(1:h,1:w);

ycbcr420 = zeros(h,w,3);
ycbcr420(:,:,1) = Y;
ycbcr420(:,:,2) = Cb_rec;
ycbcr420(:,:,3) = Cr_rec;

ycbcr420(2:2:h-1, 1:2:w, 2) = 0.5 * (ycbcr420(1:2:h-2, 1:2:w, 2) + ycbcr420(3:2:h, 1:2:w, 2));
ycbcr420(2:2:h-1, 1:2:w, 3) = 0.5 * (ycbcr420(1:2:h-2, 1:2:w, 3) + ycbcr420(3:2:h, 1:2:w, 3));
ycbcr420(1:2:h, 2:2:w-1, 2) = 0.5 * (ycbcr420(1:2:h, 1:2:w-2, 2) + ycbcr420(1:2:h, 3:2:w, 2));
ycbcr420(1:2:h, 2:2:w-1, 3) = 0.5 * (ycbcr420(1:2:h, 1:2:w-2, 3) + ycbcr420(1:2:h, 3:2:w, 3));

ycbcr420(:,w,2:3) = ycbcr420(:,w-1,2:3);
ycbcr420(h,:,2:3) = ycbcr420(h-1,:,2:3);

Cb_rec = ycbcr420(:,:,2);
Cr_rec = ycbcr420(:,:,3);

R = Y + 1.402*(Cr_rec - 128);
G = Y - 0.344136*(Cb_rec - 128) - 0.714136*(Cr_rec - 128);
B = Y + 1.772*(Cb_rec - 128);

B = cat(3,R,G,B);
B = max(min(B,255),0);
B = uint8(B);

figure;
imshow(B);
