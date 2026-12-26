// asg2 nested
module t(input clk, input [7:0] a, b, output logic [7:0] g, h); logic [3:0] x; always_comb g = (x = a); assign h = a[3:0]; endmodule
