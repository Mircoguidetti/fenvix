module ck214_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 166;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck214(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [4:0] y_r0, output [15:0] y_r1, output [3:0] y_r2, output [4:0] y_r3, output [0:0] y_r4, output [4:0] y_r5);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck214_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(a), .x((b >> 1)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck214_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x(((4 | o00) + (a == b))), .o(o01), .z(z01));
  reg [4:0] r0 = 0;
  always @(posedge rst, posedge ck2) if (rst == 1'b1) r0 <= 5'd28; else begin if (a) r0 <= (b ^ d); else if (b) r0 <= r0 + 1; end
  reg [15:0] r1 = 5002;
  always @(posedge clk) begin if (a) r1[0:0] <= (o00 & (z00 + r0)); r1[15:1] <= z01; end
  reg [3:0] r2;
  initial r2 = 2;
  always @(posedge ck2) r2 <= r2;
  reg [4:0] r3;
  always @(posedge rst, posedge clk) if (rst != 0) r3 <= 5'd16; else begin if (a) r3 <= ((r0 ? b : r2) == 4'd5); else if (b) r3 <= r3 + 1; end
  reg [0:0] r4 = 1;
  always @(negedge clk) begin if (a) r4 <= (c + r2); else if (b) r4 <= r4 + 1; end
  reg [4:0] r5;
  always @(posedge ck2) r5 <= o01;
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_r5 = r5;
endmodule
