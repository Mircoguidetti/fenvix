module t(input clk, input signed [3:0] s, input signed [3:0] r, input [15:0] a, output reg q); reg [7:-8] m; always @(posedge clk) begin m<=a; q<=m[r+s]; end endmodule
