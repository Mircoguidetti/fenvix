module t(input clk, input [3:0] a, b, output reg [3:0] y, output reg c, output reg [7:0] d); always @(posedge clk) begin {c, y} <= a + b; {d[7:4], d[1:0]} <= a * b; d[3:2] <= a - b; end endmodule
