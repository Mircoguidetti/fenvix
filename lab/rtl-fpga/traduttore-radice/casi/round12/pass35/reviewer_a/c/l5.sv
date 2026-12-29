module t(input clk, input [2:0] n, input [31:0] v, output reg [3:0] q); integer k; always @(posedge clk) begin k=n; q<=v[k*4+3-:4]; end endmodule
