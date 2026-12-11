function xcen = hlmed(x)

% computes the Hodges-Lehmann estimator of central tendency
% it is robust estimate of the population median
% and more efficient that using the sample median
% also as efficient as the sample mean for symmetric normal

% note: this currently only works for 1D input

n = length(x);
xmat = repmat(x(:),[1,n]);
averset = 0.5*(xmat + transpose(xmat));

xcen = median(averset(:));
