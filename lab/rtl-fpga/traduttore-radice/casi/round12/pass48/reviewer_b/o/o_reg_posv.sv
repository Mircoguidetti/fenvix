module t(input clk, input [1:0] a, input b, input [3:0] d, output logic [3:0] q, output [1:0] x); logic w = 1'b1; always_ff @(posedge clk) w <= a[0];
 wire v = ~w & ~b; always_ff @(posedge v) q <= q + d; assign x = 0;
endmodule
