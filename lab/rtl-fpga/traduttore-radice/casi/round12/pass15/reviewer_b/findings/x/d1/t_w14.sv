module drv(input [7:0] d, output [7:0] q); assign q = d; endmodule
module drvc(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d; endmodule
module t_w14(input clk, input [1:0] p, q, input [7:0] d, output logic [7:0] o); logic [7:0] m [4][4]; always_ff @(posedge clk) begin m[p+1][q] <= d; end assign o = m[p][q]; endmodule
