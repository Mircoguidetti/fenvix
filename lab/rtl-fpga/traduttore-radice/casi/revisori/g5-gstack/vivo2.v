module t(input clk, input [7:0] x, output reg [7:0] y, output [7:0] z);
reg [7:0] a; wire [7:0] m = a + 1; reg [7:0] n; always @* n = m ^ 8'h55;
always @(posedge clk) begin a <= x; end
always @* y = n; assign z = a;
endmodule
