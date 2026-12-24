module ck138_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 3;
  always @(posedge ck or posedge r) if (r) o <= 3; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck138_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck138(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [7:0] y_r1, output [15:0] y_r2, output [4:0] y_r3, output [15:0] y_r4);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck138_c0 #(3) u00 (.ck(ck2), .r(rst), .en(a), .x((c < (b >> 1))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck138_c0 u01 (.ck(ck2), .r(rst_n), .en(1'b1), .x(((0 == b) - ~b)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck138_c1 u10 (.ck(clk), .r(rst), .en(b), .x(((9 < c) + o01)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck138_c1 u11 (.ck(clk), .r(rst), .en(1'b1), .x(z01), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(negedge clk) if (rst != 0) r0 <= 16'd29126; else if (a) r0 <= ((o01 ^ r0) + o01);
  reg [7:0] r1 = 48;
  always @(posedge ri or posedge ck2) if (ri == 1) r1 <= 8'd146; else begin if (a) r1 <= z10; else if (b) r1 <= r1 + 1; end
  reg [15:0] r2 = 13744;
  always @(posedge ck2) if (a) r2 <= 8'd15;
  reg [4:0] r3;
  always @(negedge ck2) begin if (a) r3 <= (~0 | (b < o10)); else if (b) r3 <= r3 + 1; end
  reg [15:0] r4 = 9381;
  always @(posedge clk) begin if (a) r4 <= ((o11 + r1) < {b, r3}); else if (b) r4 <= r4 + 1; end
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_o10 = o10;
  assign y_z10 = z10;
  assign y_o11 = o11;
  assign y_z11 = z11;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
endmodule
