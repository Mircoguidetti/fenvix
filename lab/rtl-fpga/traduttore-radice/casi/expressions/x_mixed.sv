module x_mixed(input clk, input [3:0] a, output reg [3:0] q, output reg [3:0] r, output reg [3:0] s, output reg [3:0] t, output reg [3:0] u, output reg [3:0] v, output reg [3:0] w);
 always @(posedge clk) begin q <= ~(a / 4'd0); r <= ~(a % 4'd0); s <= ~(a[0] ? 4'bx : 4'bx); t <= ~(4'bx & a); u <= ~(1'b1 ? 4'd3 / 4'd0 : a); v <= (4'bx ^ (4'b1010 ^ a)); w <= ~((a & 4'd0) / 4'd0); end
endmodule
