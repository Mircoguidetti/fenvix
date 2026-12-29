module rr(input [3:0] i, output [3:0] o); assign o = i; endmodule
module ss(output logic [3:0] o); endmodule
module t(input clk, input [3:0] a, output [3:0] q);
wire [3:0] k; ss u(k);
rr u9(k, q);
endmodule
