//C clk=2
module x_div(input clk, input [63:0] a, b, output reg [63:0] q, output reg [63:0] r); integer i; reg [64:0] t; reg [63:0] qq; always @* begin t = 0; for (i = 63; i >= 0; i = i - 1) begin t = {t[63:0], a[i]}; if (t >= b) begin t = t - b; qq[i] = 1; end else qq[i] = 0; end end always @(posedge clk) begin q <= qq; r <= t; end endmodule
