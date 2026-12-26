module cast1(input [7:0] a, b, input [31:0] w, output [15:0] s, output [63:0] m, output [15:0] t, output [8:0] u, output [15:0] v);
  assign s = 16'(a + b);      // number of bits
  assign m = 64'(w * a);
  typedef logic [15:0] half; assign t = half'(a + b);
  wire [7:0] n = a + b; assign u = n; assign v = {8'(a + b)};
endmodule
