% 制冷实验台载冷剂槽降阶算例。仅使用 MATLAB 基础功能。
% 参数取自 run_design_simulations.m，固定 Te=-10 ℃，直接控制槽温。
C = 0.005*1035*3750 + 2000;
F = 250/3;
G = F*(1-exp(-39.17/F));
beta = 1-G/F;
target = -4;
base = (G*(target+10)-0.4575*(22-target))/beta-10;
for loadW = [50 300]
    for closed = [false true]
        T = target;
        integral = 0;
        temp = zeros(14401,1);
        power = zeros(14400,1);
        for k = 1:14400
            temp(k) = T;
            err = target-T;
            command = base + closed*(30*err+.03*integral);
            u = min(500,max(0,command));
            power(k) = u;
            if closed && (command==u || (command<0 && err>0) || (command>500 && err<0))
                integral = integral + err;
            end
            T = T + (beta*(u+10)+0.4575*(22-T)+loadW-G*(T+10))/C;
        end
        temp(end) = T;
        lastOutside = find(abs(temp-target)>.1,1,'last');
        if isempty(lastOutside), settle = 0;
        elseif lastOutside==numel(temp), settle = NaN;
        else, settle = lastOutside;
        end
        sat = power==0 | power==500;
        edges = find(diff([false;sat;false]))-1;
        fprintf('load=%g PI=%d settle=%g lateError=%.12f saturated=%d s\n', ...
            loadW,closed,settle,mean(temp(end-599:end))-target,nnz(sat));
        disp(reshape(edges,2,[])');
    end
end
