module t(input clk, input rst, input [7:0] d, input v, output reg [31:0] h, output reg [2:0] n, output reg done); // packs bytes with a variable place
always @(posedge clk) if (rst) begin h <= 0; n <= 0; done <= 0; end else begin done <= 0; if (v) begin h[n[1:0]*8 +: 8] <= d; n <= n + 1; if (n[1:0] == 3) done <= 1; end end endmodule
