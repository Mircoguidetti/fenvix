module s(input clk, output logic q); always_ff @(posedge clk) q <= !q; endmodule
module t(input clk, output [3:0] y); logic [3:0] w = 4'd7; s u[3:0](clk, w); assign y = w; endmodule
