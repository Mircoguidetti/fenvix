module z_initial_block(input clk, input a, input [3:0] x, output reg [3:0] q); reg [3:0] r; initial r = 4'bz1z1; always @(posedge clk) begin if (a) r <= x; q <= r; end endmodule
