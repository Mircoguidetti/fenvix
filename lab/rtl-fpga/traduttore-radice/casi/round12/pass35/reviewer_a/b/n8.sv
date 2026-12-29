module t(input clk, input signed [3:0] s, input signed [3:0] r, input [7:0] a, output reg [7:0] q); reg [7:0] m [-8:7]; always @(posedge clk) begin m[s]<=a; q<=m[r]; end endmodule
