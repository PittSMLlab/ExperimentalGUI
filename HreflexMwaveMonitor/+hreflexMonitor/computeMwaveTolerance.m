function [bounds,isWithinTol] = computeMwaveTolerance( ...
    baselineMwaveMv,mwaveMv,options)
%COMPUTEMWAVETOLERANCE M-wave tolerance bounds around a baseline value.
%
%   Computes tolerance bounds centered on a per-leg baseline (target)
%   M-wave amplitude, and whether given M-wave amplitude(s) fall within
%   them. The half-width is TOLERANCEFRACTION times REFERENCEMV: the
%   baseline itself by default (+-10% of baseline), or the leg's M-max
%   as the monitor uses it (+-25% of M-max; see
%   RUNHREFLEXMWAVEMONITORLIVE). The lower bound never goes below 0,
%   since an M-wave amplitude cannot be negative. Pure arithmetic -- no
%   plotting, no prompting -- so the monitor and its tests share one
%   tolerance definition.
%
%   NOTE: with an M-max reference and a baseline below
%   TOLERANCEFRACTION * M-max (SpinalAdapt targets about 10-20% of
%   M-max), the lower bound is 0, so no M-wave can fall below the
%   window. This was a deliberate study-lead choice (2026-12-04).
%
% Inputs:
%   baselineMwaveMv - scalar; per-leg baseline M-wave amplitude (mV),
%                     from PROMPTHREFLEXBASELINE or a test fixture
%   mwaveMv         - array of M-wave amplitudes (mV) to check against
%                     the bounds; [] to compute bounds only
%
% Optional Name-Value Inputs:
%   toleranceFraction - scalar in (0,1); half-width of the tolerance
%                        band as a fraction of REFERENCEMV (default:
%                        0.10)
%   referenceMv       - scalar; amplitude (mV) the fraction applies to,
%                        e.g. the leg's M-max. Default NaN uses
%                        BASELINEMWAVEMV (i.e. +-10% of baseline).
%
% Outputs:
%   bounds      - 1x2 array [lowerBound upperBound], mV; lowerBound is
%                 floored at 0
%   isWithinTol - logical array, same size as mwaveMv; true where
%                 within [lowerBound, upperBound] inclusive
%
% Toolbox Dependencies:
%   None
%
% See also PROMPTHREFLEXBASELINE, RUNHREFLEXMWAVEMONITORLIVE,
%   COMPUTEMWAVEALERT.

arguments
    baselineMwaveMv (1,1) double {mustBePositive}
    mwaveMv double = []
    options.toleranceFraction (1,1) double ...
        {mustBePositive,mustBeLessThan(options.toleranceFraction,1)} = 0.10
    options.referenceMv (1,1) double = NaN
end

referenceMv = options.referenceMv;
if isnan(referenceMv)
    referenceMv = baselineMwaveMv;
elseif referenceMv <= 0
    error('computeMwaveTolerance:invalidReference', ...
        'referenceMv must be positive (got %g).',referenceMv);
end

halfWidthMv = options.toleranceFraction * referenceMv;
bounds = [max(0,baselineMwaveMv - halfWidthMv), ...
    baselineMwaveMv + halfWidthMv];
isWithinTol = mwaveMv >= bounds(1) & mwaveMv <= bounds(2);

end
