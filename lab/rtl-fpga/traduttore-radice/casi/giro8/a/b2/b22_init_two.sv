module b22_init_two(input clk, input a, input [3:0] d, output reg [3:0] q);
reg [3:0] t = 4'd3; initial t = 4'd12; always @(posedge clk) begin if (a) t <= d; q <= t; end
endmodule
