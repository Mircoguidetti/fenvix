module x_select(input clk, input [3:0] a, output reg [3:0] q, output reg r, output reg [3:0] s, output reg [3:0] t);
 always @(posedge clk) begin q <= a ? 4'bx : ~4'bx; r <= (a == 4'bx) || !(a != 4'bx); s <= 1'bx ? a : ~a; t <= !1'bx ? a : ~a; end
endmodule
