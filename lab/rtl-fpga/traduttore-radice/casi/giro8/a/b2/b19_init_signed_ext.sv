module b19_init_signed_ext(input clk, input a, input [3:0] d, output reg [9:0] q);
reg [9:0] t = 4'sb1010; reg signed [9:0] u = -3; always @(posedge clk) begin if (a) t <= d; if (d[0]) u <= t; q <= t ^ u; end
endmodule
