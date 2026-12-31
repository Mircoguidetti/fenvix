module t(input clk, input [1:0] a, input b, input [3:0] d, output logic [3:0] q, output [1:0] x); struct packed {logic x, y;} s = 2'b11; always_comb begin s.x = a[0]; s.y = b; end wire w = s.x;
 always_ff @(negedge w) q <= q + d; assign x = 0;
endmodule
