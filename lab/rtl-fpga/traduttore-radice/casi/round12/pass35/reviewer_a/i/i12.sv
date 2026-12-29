module t(input clk, input signed [2:0] n, input [15:0] d, output reg [1:0] y); reg [1:0] m [-4:3]; always @(posedge clk) begin m[n]<=d; y<=m[-n]; end endmodule
