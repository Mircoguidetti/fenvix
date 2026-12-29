module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [7:0] y); logic [7:0] w = 8'd77; s u(clk, w); assign y = w; endmodule
