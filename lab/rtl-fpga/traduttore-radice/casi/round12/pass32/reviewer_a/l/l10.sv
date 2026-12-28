// l10 child clocked output, parent posedge
module s(input clk, output logic q); always @(posedge clk) q <= ~q; endmodule
module t(input clk, output reg [3:0] n); logic d = 1'b1; s u(clk, d); always @(posedge d) n <= n + 1; endmodule
