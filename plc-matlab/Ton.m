classdef Ton < handle
    % TON - IEC 61131-3 style on-delay timer.
    %   Q goes TRUE when IN has been TRUE continuously for PT seconds.
    properties
        PT double = 0      % preset time [s]
        ET double = 0      % elapsed time [s]
        Q  logical = false % output
    end
    methods
        function obj = Ton(pt)
            if nargin > 0, obj.PT = pt; end
        end
        function q = update(obj, in, dt)
            if in
                obj.ET = min(obj.ET + dt, obj.PT);
            else
                obj.ET = 0;
            end
            obj.Q = in && obj.ET >= obj.PT;
            q = obj.Q;
        end
    end
end
