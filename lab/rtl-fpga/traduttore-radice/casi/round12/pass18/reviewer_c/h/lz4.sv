module t(input clk, input [7:0] a, output logic [15:0] o); function automatic [15:0] q(input [15:0] n, d); return n / d + 3; endfunction assign o = q(1000, 0) + a; endmodule
