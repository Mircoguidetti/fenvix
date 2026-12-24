module ck28_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 76;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck28_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 132;
  always @(posedge ck or posedge r) if (r) o <= 118; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck28(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [7:0] y_r1, output [4:0] y_r2, output [7:0] y_r3);
  wire ri = ~(rst_n);
  wire rk = rst;
  wire [7:0] o00, z00; ck28_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x(((e ? e : b) ^ d)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck28_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x(c), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck28_c1 u10 (.ck(clk), .r(rst), .en(1'b1), .x((o00 < o01)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck28_c1 #(3) u11 (.ck(ck2), .r(rst), .en(1'b1), .x(((z10 ? z00 : c) - (d >> 1))), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge clk) case (c[1:0]) 0: r0 <= ~3; 1: r0 <= ~(z01 >> 1); 3: r0 <= ~r0; endcase
  reg [7:0] r1 = 237;
  always @(posedge clk) r1[4:0] <= c;
  always @(posedge clk) r1[7:5] <= ((o11 >> 1) ^ (z11 ? o00 : z11));
  reg [4:0] r2;
  always @(posedge rk, negedge clk) if (rk) r2 <= 5'd20; else r2 <= (d ^ r2);
  reg [7:0] r3 = 199;
  always @(posedge ri or posedge ck2) if (ri == 1) r3 <= 8'd66; else begin if (a) r3 <= ((4 - o11) + d); else if (b) r3 <= r3 + 1; end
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
endmodule
