module ck22_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck22_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 4; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck22(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [15:0] y_r1, output [7:0] y_r2, output [7:0] y_r3, output [7:0] y_r4);
  wire [2:0] o00, z00; ck22_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(a), .x({b, e}), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck22_c0 u01 (.ck(ck2), .r(rst), .en(b), .x((a & z00)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck22_c1 #(3) u10 (.ck(ck2), .r(rst), .en(a), .x(({o01, o00} | (8'd236 + 7))), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck22_c1 u11 (.ck(ck2), .r(rst_n), .en(a), .x({c, z10}), .o(o11), .z(z11));
  reg [15:0] r0 = 48115;
  always @(posedge rst or posedge clk) if (rst & 1'b1) r0 <= 16'd2775; else if (a) r0 <= (4 ^ z10);
  reg [15:0] r1;
  always @(posedge ck2) begin r1[2:0] <= ((z10 >> 1) ? r0 : ~o01); r1[15:3] <= 1'd1; end
  reg [7:0] r2;
  always @(posedge rst or posedge clk) begin r2 <= 8'd224; if (rst) r2 <= 8'd27; end
  reg [7:0] r3;
  always @(negedge ck2) if (rst === 1'b1) r3 <= 8'd180; else begin if (a) r3 <= o11; else if (b) r3 <= r3 + 1; end
  reg [7:0] r4;
  always @(posedge clk) if (a) r4 <= ((e ^ z11) == (o11 < c));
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
