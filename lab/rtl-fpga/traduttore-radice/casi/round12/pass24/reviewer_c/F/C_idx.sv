module top(input signed [7:0] s, input [7:0] a, input [255:0] t, output y, e, g, k, output [7:0] ab, ae, output lt, le);
  wire signed [7:0] h = s >>> 2; wire signed [15:0] h16 = h;
  assign y = t[a + 8'(h16 >>> 1)];  wire signed [15:0] u = h16 >>> 1; assign e = t[8'(a + u[7:0])];
  assign g = a inside {[8'd3 : a + 8'(h16 >>> 1)]}; wire [7:0] z = a + u[7:0]; assign k = a >= 3 && a <= z;
  assign ab = 8'(a + 8'(s >>> 2)); assign ae = a + h;
  assign lt = 16'(16'(s >>> 2) + a) < 16'd100; wire [15:0] w = h16 + {8'd0, a}; assign le = w < 100;
endmodule
