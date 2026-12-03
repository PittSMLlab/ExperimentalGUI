function HS = FindKinHS(start, stop, ankdata, n)
%FINDKINHS Find heel strike as a local maximum of a limb-angle trace.
%
%   Scans from start to stop and returns the first index ii such that
% ankdata(ii) is greater than or equal to all values in the n-sample
% window on each side. The >= comparisons handle the rare case where
% consecutive samples share the same maximum value.
%
% Inputs:
%   start   - first sample index to search (scalar integer)
%   stop    - last sample index to search (scalar integer)
%   ankdata - limb-angle trace (numeric vector)
%   n       - half-width of the local-maximum window (scalar integer)
%
% Outputs:
%   HS - sample index of the detected heel strike; stop if no sample
%        qualifies, empty if start > stop
%
% Toolbox Dependencies:
%   None
%
% See also FINDKINTO.

for ii = start:stop
    if ii == 1
        beforeIdx = 1;
    elseif (ii - n) < 1
        beforeIdx = 1:ii - 1;
    else
        beforeIdx = ii - n:ii - 1;
    end
    if ii == stop
        afterIdx = stop;
    elseif (ii + n) > stop
        afterIdx = ii + 1:stop;
    else
        afterIdx = ii + 1:ii + n;
    end
    if all(ankdata(ii) >= ankdata(beforeIdx)) ...
            && all(ankdata(ii) >= ankdata(afterIdx))
        break;
    end
end

HS = ii;

end
