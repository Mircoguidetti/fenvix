module x_compare(input clk, input [3:0] a, input [5:0] b, output reg q, output reg r, output reg s, output reg t, output reg [3:0] u, output reg v);
 always @(posedge clk) begin q <= a == 4'b1x0x; r <= b != 6'bx; s <= a === 4'bx; t <= a == 4'b01x1; u <= a[0] ? 4'bx : a; v <= a !== 4'b1x00; if (b == 6'bxxxxxx) u <= 4'b1x01; end
endmodule
