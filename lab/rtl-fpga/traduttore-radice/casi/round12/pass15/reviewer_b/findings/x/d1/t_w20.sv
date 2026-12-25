module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w20(input clk, input [1:0] p, input d, output logic [4:1] o); always_ff @(posedge clk) o[p] <= d; endmodule
