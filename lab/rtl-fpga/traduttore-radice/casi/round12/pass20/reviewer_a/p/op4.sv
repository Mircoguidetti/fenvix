
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = {a ~^ b, a ^~ b, ~&a, ~|b, ~^s}; wire [7:0] z = ~(a ^ b); assign e = {z, z, ~(&a), ~(|b), ~(^s)};
endmodule
