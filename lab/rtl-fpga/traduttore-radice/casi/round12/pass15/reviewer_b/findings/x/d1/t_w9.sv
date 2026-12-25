module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w9(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; always_comb begin m = '{default:0}; m[p - 1] = d; end assign o = m[7]; endmodule
