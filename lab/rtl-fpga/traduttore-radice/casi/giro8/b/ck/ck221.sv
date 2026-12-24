module ck221_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 5; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck221_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck221(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [3:0] y_r0, output [4:0] y_r1, output [15:0] y_r2, output [15:0] y_r3, output [0:0] y_r4);
  wire ri = !rst_n;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck221_c0 u00 (.ck(ck2), .r(rst_n), .en(1'b1), .x(d), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck221_c0 u01 (.ck(clk), .r(rst), .en(b), .x(((z00 >> 1) >> 1)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck221_c1 u10 (.ck(ck2), .r(rst), .en(a), .x(~((4 ^ o00))), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck221_c1 #(3) u11 (.ck(clk), .r(rst_n), .en(b), .x(((a | c) < (c & z10))), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(posedge clk) if (~rj) r0 <= 4'd12; else if (a) r0 <= c;
  reg [4:0] r1;
  always @(posedge clk) begin if (b) r1[0:0] <= ((d | a) & (z01 < z10)); if (b) r1[4:1] <= ~((r0 ? z10 : c)); end
  reg [15:0] r2;
  always @(posedge clk or negedge rj) if (~rj) r2 <= 16'd47120; else r2 <= 8'd40;
  reg [15:0] r3 = 51755;
  always @(posedge clk) if (rst_n == 0) r3 <= 16'd13886; else if (a) r3 <= ({r1, r2} | d);
  reg [0:0] r4 = 1;
  always @(posedge clk) begin if (a) r4 <= (r3 + a); else if (b) r4 <= r4 + 1; end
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
