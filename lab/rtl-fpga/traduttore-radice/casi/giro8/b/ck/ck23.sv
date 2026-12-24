module ck23_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck23(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [0:0] y_r1, output [15:0] y_r2, output [3:0] y_r3, output [3:0] y_r4);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck23_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(a), .x(((0 ^ 8'd96) + (a < e))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck23_c0 #(3) u01 (.ck(clk), .r(rst), .en(1'b1), .x(((b < a) >> 1)), .o(o01), .z(z01));
  reg [4:0] r0;
  initial r0 = 12;
  always @(negedge clk) if (b) r0[2:0] <= ~(o01 - d);
  always @(posedge clk) if (b) r0[4:3] <= z00;
  reg [0:0] r1;
  initial r1 = 0;
  always @(posedge rst, posedge clk) if (rst) r1 <= 1'd0; else r1 <= ((r1 ^ o01) - e);
  reg [15:0] r2;
  always @(posedge clk) r2 <= (0 | 8'd46);
  reg [3:0] r3 = 2;
  always @(posedge clk) begin r3[2:0] <= (r0 | {r1, z01}); r3[3:3] <= ((r2 < a) < a); end
  reg [3:0] r4;
  always @(negedge clk) if (b) r4[0:0] <= z01;
  always @(negedge ck2) r4[3:1] <= ((z01 ? r2 : r0) >> 1);
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
endmodule
