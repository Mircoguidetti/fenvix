module ck129_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck129(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [15:0] y_r0, output [4:0] y_r1, output [15:0] y_r2, output [4:0] y_r3);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck129_c0 u00 (.ck(clk), .r(rst_n), .en(b), .x((a < (d ? 2 : a))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck129_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x((~d >> 1)), .o(o01), .z(z01));
  reg [15:0] r0 = 41230;
  always @(posedge clk, negedge rj) if (~rj) r0 <= 16'd13161; else begin if (a) r0 <= ((d - c) >> 1); else if (b) r0 <= r0 + 1; end
  reg [4:0] r1;
  always @(negedge ck2) if (~rj) r1 <= 5'd9; else begin if (a) r1 <= (e | (o00 < e)); else if (b) r1 <= r1 + 1; end
  reg [15:0] r2;
  always @(posedge clk) if (a) r2 <= e;
  reg [4:0] r3 = 27;
  always @(negedge clk) r3 <= ((d - r2) | r0);
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
endmodule
