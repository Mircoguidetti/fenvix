module t(input clk, input [3:0] n, input [31:0] d, output reg [3:0] q); always @(posedge clk) begin q<=d[n-:4]; end endmodule
