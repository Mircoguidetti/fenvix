package p; localparam int W = 5; typedef logic signed [W-1:0] t; function automatic t inc(t x); return x + 1; endfunction parameter t K = -4; endpackage
module d30_pkg import p::*; (input clk, input [7:0] a, output reg [7:0] q); t v; assign v = a; always_ff @(posedge clk) q <= inc(v) + p::K;
endmodule
