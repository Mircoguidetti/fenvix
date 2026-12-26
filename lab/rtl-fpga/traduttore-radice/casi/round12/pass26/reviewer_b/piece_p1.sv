module p1(input [7:0] a, output y, output [15:0] z, output w);
  logic signed [1:0][3:0] v; assign v = a; logic signed [3:0] s; assign s = a[3:0]; assign y = v[1:0] == s;
  localparam logic signed [1:0][3:0] K = 8'h93; localparam logic [15:0] L = K[1:0]; assign z = L;
  if (K[1:0] < 0) assign w = 1; else assign w = a[0];
endmodule
