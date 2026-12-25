module dl(input clk, input [3:0] a, b, output reg [3:0] y, z); always @(posedge clk) begin y <= #1 a; z <= #1 b; if (b[0]) z <= #1 a; end endmodule
