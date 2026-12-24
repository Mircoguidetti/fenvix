module h18_init_x(input clk, input e, input [3:0] a, output reg [3:0] q); reg [3:0] t = 4'b1x0x; initial q = 4'bx; always @(posedge clk) if (e) begin t <= a; q <= t; end endmodule
