function [f, J] = PSRefineLightCost(L, I)

% [f, J] = PSRefineLightCost(L, I)
%
% 用于细化照明方向和强度的成本函数。
%
% INPUT:
%   L: 照明方向的（3*M）x1矢量，可以“重塑”为3xM照明矩阵。
%   I: 用于强度测量的MxN矩阵。
%
% OUTPUT:
%   f: 强度误差的（M*N）x1矢量。
%   J: “f”在“L”上的雅可比矩阵的（M*N）x（3*M）矩阵。


[M, N] = size(I);

L = reshape(L, [3 M]);

f = L'*(L'\I) - I;
f = f(:);

if (nargout > 1)
  J = zeros(M*N, 3*M);
  LLinv = inv(L*L');
  for i = 1:M
    for k = 1:3
      dL = zeros(3, M);
      dL(k,i) = 1;
      df = dL'*LLinv*L - L'*LLinv*(dL*L'+L*dL')*LLinv*L + L'*LLinv*dL;
      Ji = df * I;
      J(:,(i-1)*3+k) = Ji(:);
    end
  end
end
