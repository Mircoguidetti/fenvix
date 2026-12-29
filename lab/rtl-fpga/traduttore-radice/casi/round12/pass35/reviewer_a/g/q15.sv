module t(input clk, input [3:0] n, input [31:0] d, output reg [3:0] q); integer k; always @(posedge clk) begin k=n; q<=d[k-:4]; end endmodule
