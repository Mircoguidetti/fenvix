
module t65(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q; logic [99:0] sr; always_ff @(posedge clk) begin sr <= {sr[83:0], a}; if (rst) sr[n*8 +: 8] <= s; q <= sr[i*4 +: 16] ^ sr[99 -: 16]; end assign y = q; assign e = q;
endmodule
