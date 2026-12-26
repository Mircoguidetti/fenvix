// fa1 named args out of order
module t(input clk, input [7:0] a, output [7:0] g, h); function automatic [7:0] f(input [3:0] x, input [3:0] y = 2, z); return {x + y, z}; endfunction assign g = f(.z(a[3:0]), .x(a[7:4])); assign h = {4'(a[7:4] + 2), a[3:0]}; endmodule
