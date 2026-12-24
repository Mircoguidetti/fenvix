module g26_nonblocking_loopback(input clk, input [3:0] a, output reg [3:0] q, r); reg [3:0] t; always @(posedge clk) begin q <= t; t <= a; r <= t; t <= t ^ a; end endmodule
