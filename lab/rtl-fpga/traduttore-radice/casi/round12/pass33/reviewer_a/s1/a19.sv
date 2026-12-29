module s(input clk, input logic e = 1'b1, output logic q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input [3:0] d, output [3:0] y); logic [3:0] w; always_ff @(posedge clk) w <= d; for (genvar i=0;i<4;i++) s u(clk, w[i], y[i]); endmodule
