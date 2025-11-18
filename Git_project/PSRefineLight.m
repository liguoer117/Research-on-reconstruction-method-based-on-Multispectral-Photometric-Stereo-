function L = PSRefineLight(L0, I, mask, options)

% L = PSRefineLight(L0, I, mask, options)
%
% 优化初始照明校准。
%
% 输入“options”是一个具有以下支持字段的结构：
%   'nSamples': 从优化中使用的输入“I”中获取的样本数，默认为｛1000｝。

if (~exist('options', 'var'))   options = [];   end
if (~isfield(options, 'nSamples'))   options.nSamples = 1000;   end

% 调整输入大小。
[N1, N2, M] = size(I);
N = N1*N2;
I = reshape(I, [N, M]);

% 对所有图像中有效的像素进行采样。
validIdx = find(all(mask, 3));
sampleIdx = validIdx(randi(length(validIdx), [options.nSamples 1]));
sampleIdx = unique(sampleIdx);

% 创建MxN强度测量值以进行优化。
I = I(sampleIdx, :)';

% 运行优化。
fcn = @(L)PSRefineLightCost(L, I);
optimOpts = struct('Jacobian', 'on');
L = NonlinearLeastSquares(fcn, L0(:), [], [], optimOpts);
L = reshape(L, size(L0));
