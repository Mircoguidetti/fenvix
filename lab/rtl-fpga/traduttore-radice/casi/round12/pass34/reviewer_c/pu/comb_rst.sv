module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t; reg [3:0] r; always @(posedge clk) r <= a; always @* begin t = 0; if (r[0]) t = 1; end
always @(posedge clk or posedge t) if (t) q <= 0; else q <= q + 1;
endmodule
