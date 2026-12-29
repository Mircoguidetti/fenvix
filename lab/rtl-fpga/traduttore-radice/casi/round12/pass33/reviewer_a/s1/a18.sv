module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= 4'd1; endmodule
module t(input clk, output logic [3:0] y); logic [3:0] w = 4'd7; s u(clk, w); always_ff @(posedge clk) y <= w; endmodule
