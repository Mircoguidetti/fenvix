// l11 same without a value
module s(input clk, output logic q); initial q = 1; always @(posedge clk) q <= ~q; endmodule
module t(input clk, output reg [3:0] n); logic d; s u(clk, d); always @(posedge d) n <= n + 1; endmodule
