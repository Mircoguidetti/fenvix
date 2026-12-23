module t(input clk, input rst, input [3:0] x, output [3:0] z, w); reg [3:0] m, n; always @(posedge clk or posedge rst) if (rst) m <= 0; else begin m <= x; n <= m; end assign z = m, w = n;  endmodule
