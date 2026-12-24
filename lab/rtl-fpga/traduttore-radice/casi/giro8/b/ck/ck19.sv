module ck19_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck19_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck19(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [15:0] y_r1, output [0:0] y_r2, output [15:0] y_r3, output [3:0] y_r4);
  wire ri = rst_n == 0;
  wire [2:0] o00, z00; ck19_c0 u00 (.ck(clk), .r(rst_n), .en(b), .x(1'd1), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck19_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(b), .x(((b ? o00 : 4'd6) >> 1)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck19_c1 u10 (.ck(ck2), .r(rst), .en(a), .x(((b ? 8'd91 : c) ? b : (e + e))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck19_c1 u11 (.ck(ck2), .r(rst_n), .en(b), .x(o00), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge ck2) if (b) r0[2:0] <= (z00 + (o01 ^ z10));
  always @(negedge ck2) r0[4:3] <= o01;
  reg [15:0] r1;
  initial r1 = 42281;
  always @(posedge clk) if (rst_n == 0) r1 <= 16'd45624; else begin if (a) r1 <= ((z10 & c) >> 1); else if (b) r1 <= r1 + 1; end
  reg [0:0] r2;
  always @(negedge ck2) if (ri == 1) r2 <= 1'd0; else r2 <= o01;
  reg [15:0] r3;
  always @(negedge clk) if (b) r3[6:0] <= z01;
  always @(negedge clk) r3[15:7] <= {r0, e};
  reg [3:0] r4;
  always @(posedge clk) if (a) r4[2:0] <= (e + r2);
  always @(posedge clk) r4[3:3] <= {c, r3};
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
