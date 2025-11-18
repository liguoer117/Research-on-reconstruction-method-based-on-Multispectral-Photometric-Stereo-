addpath('DfGBox');
addpath('NLLSBox');
addpath('Utils');
clc;
clear all;
close all;
%%识别圆心坐标与半径并且保存为txt文件
for iProbe=1:2
    imgptr = strcat('D:\\PSLML\\PSDATA\\LightProbe-',num2str(iProbe),'\\0518\\mask.png');
    % 读取图像
    img = imread(imgptr);
    % 将图像转换为灰度图像
    grayImg = im2gray(img);
    
    % 二值化图像
    bwImg = imbinarize(grayImg);
    
    % 提取边界
    boundaries = bwboundaries(bwImg);
    
    % 初始化最小外接圆
    minEnclosingCircle = NaN;
    
    % 遍历所有边界
    for k = 1:length(boundaries)
        boundary = boundaries{k};
        % 如果边界点数小于3，则跳过
        if size(boundary, 1) < 3
            continue;
        end
        % 计算最小外接圆
        [center, radius] = fit_circle(boundary(:, 2), boundary(:, 1));
        % 如果当前圆是最小圆，则更新最小圆
        if isnan(minEnclosingCircle) || radius < minEnclosingCircle(3)
            minEnclosingCircle = [center, radius];
        end
    end
    
    % 绘制最小外接圆和圆心
    imshow(img);
    viscircles(minEnclosingCircle(1:2), minEnclosingCircle(3), 'EdgeColor', 'b');
    hold on;
    plot(minEnclosingCircle(1), minEnclosingCircle(2), 'bx', 'MarkerSize', 10, 'LineWidth', 2);
    
    % 终端显示圆心位置和半径
    fprintf('圆心位置: (%d, %d), 半径: %d\n', minEnclosingCircle(1), minEnclosingCircle(2), minEnclosingCircle(3));
    
    % 文件名  求圆参数并写入文件
   folderPath = strcat('D:\\PSLML\\PSALGORITHM\\PSBox\\data\\LightProbe-',num2str(iProbe));
    fileName = 'circle_data.txt'; 

    % 使用 fullfile 函数构建完整的文件路径
   filePath = fullfile(folderPath, fileName);

    
    %打开文件以写入模式
    fileID = fopen(filePath, 'w');
    
    %显示圆心位置和半径
    fprintf(fileID, '%10.6f\n', minEnclosingCircle(1));
    fprintf(fileID, '%10.6f\n', minEnclosingCircle(2));
    fprintf(fileID, '%10.6f\n', minEnclosingCircle(3));

    % 关闭文件
    fclose(fileID);
    
    % 提示保存完成
    disp(['坐标已保存在 ' filePath ' 文件中。']);


    % 获取圆的边界点
    boundary = boundaries{1};
    
    % 随机选择12个点
    numPoints = min(12, size(boundary, 1));  % 修正 numPoints 不超出边界点数量的限制
    randomIndices = randperm(size(boundary, 1), numPoints);
    randomPoints = boundary(randomIndices, :);
    
    % 绘制随机选择的点
    plot(randomPoints(:, 2), randomPoints(:, 1), 'ro', 'MarkerSize', 5, 'LineWidth', 2);
    
    % 定义文件夹路径和文件名
    folderPath = strcat('D:\PSLML\PSALGORITHM\PSBox\data\ManualData');
    fileName = strcat('circle',num2str(iProbe),'_pts.txt'); % 文件名
    
    % 使用 fullfile 函数构建完整的文件路径
    filePath = fullfile(folderPath, fileName);
    
    % 打开文件以写入模式
    fileID = fopen(filePath, 'w');
    
    % 输出随机选择的点的坐标到文件中
    fprintf('随机选择的点的坐标:\n');
    for i = 1:numPoints
        fprintf(fileID, '%d %d\n', randomPoints(i, 2), randomPoints(i, 1));
    end
    
    % 关闭文件
    fclose(fileID);
    disp(['12个圆周点已保存在 ' filePath ' 文件中。']);
    
end


%   Author: Ying Xiong.
%   Created: Jan 24, 2014.
rng(0);

%% Setup parameters.
% Change the 'topDir' to your local data directory.
topDir = fullfile(fileparts(mfilename('fullpath')), 'data');
% The format of output (decoded) RAW images.
rawOutSuffix = 'png';
% The image channel used to perform photometric stereo.
imgChannel = 1;
% The intensity threshold for shadow, in [0, 1].
shadowThresh = 0.1;

%% Rename the input images.
% Copy the input images from 'Original' to 'OriginalRenamed', so that one can
% keep the 'Original' folder intact.
% Uncomment following block to rename input images.
%{
fprintf('Rename input images...\n');
originalFilePattern = 'IMG_%04d';
originalFileIndices = [7518:7521, 7523:7524, 7526:7531];
originalRefIndex = 7532;
PSRenameInputImages(topDir, originalFilePattern, originalFileIndices, ...
                    originalRefIndex);
%}

%% Derender the RAW images.
% Go to the 'OriginalRenamed' folder and run the following command
%   'dcraw -v -4 -h -o 0 -r 1 1 1 1 -T *.CR2'
% You can also change the output *.tiff files to other format you prefer, say
% *.png, and change the 'rawOutSuffix' accordingly.

%% Create bounding boxes.
% Create a 'ManualData' folder, and create following files
%   obj_bbox.txt: the bounding box for the object, 4x1 vector, referenced
%                 from the 'Image_NN.tiff' images. A bbox is specified as
%                     x_min x_max y_min y_max
%   probes_bbox.txt: the bounding box for two light probes, 4x2 matrix,
%                    referenced from the 'ref.JPG' image.
%   circle_{1,2}_pts.txt: the points on the circle of each light probe, Nx2
%                         matrix, referenced from the 'ref.JPG' image
%                             x1  y1
%                             x2  y2
%                             ......
% Note that the y-direction of the coordinate system should be reverted when
% collecting these data. See README.txt for more information.

%% Crop the object and light probe.
% Uncomment following block to crop images.
%{
fprintf('Cropping images...\n');
PSCropImages(topDir, rawOutSuffix);
%}

%% Fit the light probe circle.
fprintf('Fitting light probe circles...\n');
PSFitLightProbeCircle(topDir);

%% Find the lighting directions.
fprintf('Finding light directions...\n');
PSFindLightDirection(topDir);

%% Load data and prepare to do photometric stereo.

fprintf('Loading data...\n');
% Load lighting directions.
L = textread(fullfile(topDir, 'light_directions.txt'));
% Load images.
loadOpts = struct('ImageChannel', imgChannel, ...
                  'NormalizePercentile', 99);
I = PSLoadProcessedImages(fullfile(topDir, 'Objects'), rawOutSuffix, loadOpts);
nImgs = size(I, 3);
% Create a shadow mask.
shadow_mask = (I > shadowThresh);
se = strel('disk', 5);
for i = 1:nImgs
  % Erode the shadow map to handle de-mosaiking artifact near shadow boundary.
  shadow_mask(:,:,i) = imerode(shadow_mask(:,:,i), se);
end

%% Estimate lighting strength.
fprintf('Estimating lighting strength...\n');
lsOpts = struct('nSamples', 1000);
lambda = PSEstimateLightStrength(I, shadow_mask, L, lsOpts);
dlmwrite(fullfile(topDir, 'light_strength.txt'), lambda, ...
         'precision', '%20.16f');

%% Estimate the normal vectors.
% Without using light strength estimation.
fprintf(['Estimating normal vectors and albedo (without light strength ' ...
         'estimation) ...\n']);
[rho, n] = PhotometricStereo(I, shadow_mask, L);
% Evaluate normal estimate by intensity error.
evalOpts = struct('Display', 1);
Ierr = EvalNEstimateByIError(rho, n, I, shadow_mask, L, evalOpts);

% Using light strength estimation.
fprintf(['Estimating normal vectors and albedo (with light strength ' ...
         'estimation) ...\n']);
lambda = textread(fullfile(topDir, 'light_strength.txt'));
L = repmat(lambda', [3 1]) .* L;
[rho, n] = PhotometricStereo(I, shadow_mask, L);
% Evaluate normal estimate by intensity error.
evalOpts = struct('Display', 1);
Ierr = EvalNEstimateByIError(rho, n, I, shadow_mask, L, evalOpts);

% Visualize the normal map.
figure; imshow(n); axis xy;


%% Estimate depth map from the normal vectors.
fprintf('Estimating depth map from normal vectors...\n');
p = -n(:,:,1) ./ n(:,:,3);
q = -n(:,:,2) ./ n(:,:,3);
p(isnan(p)) = 0;
q(isnan(q)) = 0;
Z = DepthFromGradient(p, q);
% Visualize depth map.
figure;
Z(isnan(n(:,:,1)) | isnan(n(:,:,2)) | isnan(n(:,:,3))) = NaN;
%mesh(Z)
surf(Z, 'EdgeColor', 'None', 'FaceColor', [0.5 0.5 0.5]);
axis equal; 
camlight(120,120);
view(-75, 30);

%把n矩阵的的排列方式改变并且命名为normal
normal=reshape(n,[3,2448,2048]);

% 最小二乘法计算最小外接圆
function [center, radius] = fit_circle(x, y)
    % 初始化A和b矩阵
    A = [x, y, ones(size(x))];
    b = -(x.^2 + y.^2);
    % 使用最小二乘法计算圆心和半径
    v = A\b;
    center = [-v(1)/2, -v(2)/2];
    radius = sqrt((v(1)^2 + v(2)^2)/4 - v(3));
end