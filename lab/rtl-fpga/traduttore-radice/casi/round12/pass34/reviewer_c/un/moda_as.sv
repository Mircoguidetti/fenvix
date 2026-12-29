module ss(input [3:0] a, output logic [3:0] o [2]); assign o[1] = a; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
wire [3:0] k [2]; ss u(a, k);
assign q = k[0];
endmodule
