module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w12(input clk, input [2:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; int i; always_ff @(posedge clk) begin i = p + 1; m[i] <= d; end assign o = m[p]; endmodule
