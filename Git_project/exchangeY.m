% We use a right-hand coordinate system such that when an image is shown, x axis
% points rightwards, y axis upwards and z axis outwards. The origin is therefore
% at the bottom-left corner. The (x,y) pixel in an image 'I' is stored at
% I(y,x). This convention only affects the I/O, where one needs to revert the y
% axis, with following examples:
%   # To display an image.
clc
clear all
close all
  I=imread('C:\Users\welbl\Desktop\zyx ps\PSBox-master\exchangeY\1.png');
imshow(I); axis xy;
%   # To write an image to hard disk.
   imwrite(I(end:-1:1, :, :), 'C:\Users\welbl\Desktop\zyx ps\PSBox-master\exchangeY\1.png');
%   # To read an image from hard disk.
   I = im2double(imread('C:\Users\welbl\Desktop\zyx ps\PSBox-master\exchangeY\1.png'));
   I = I(end:-1:1, :, :);