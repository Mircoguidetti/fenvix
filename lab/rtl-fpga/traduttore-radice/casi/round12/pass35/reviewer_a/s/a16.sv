module t(input [7:0] a, output [3:0] y); function automatic [3:0] f(input [7:0] x, input [3:0] k = 4'd3); f = x[7:4] - k; endfunction assign y = f(a) ^ f(a, 1) ^ f(.k(a[3:0]), .x(~a)); endmodule
