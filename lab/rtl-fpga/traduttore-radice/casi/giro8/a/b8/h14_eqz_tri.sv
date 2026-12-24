module h14_eqz_tri(input clk, input [1:0] a, input o, output reg [3:0] q); wire w = o ? a[0] : 1'bz; always @(posedge clk) q <= (w === 1'bz) ? 4'd7 : {3'd0, w}; endmodule
