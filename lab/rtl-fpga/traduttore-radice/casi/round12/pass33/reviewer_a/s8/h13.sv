module t(input clk, input [3:0] a, output logic [3:0] y); function static [3:0] f(input [3:0] x); logic [3:0] k = 3; k = k + x; f = k; endfunction always_ff @(posedge clk) y <= f(a); endmodule
