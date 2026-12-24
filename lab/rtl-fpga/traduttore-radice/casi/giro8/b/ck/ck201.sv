module ck201_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(negedge ck or posedge r) if (r) o <= 6; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck201(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [4:0] y_r1, output [4:0] y_r2, output [7:0] y_r3, output [7:0] y_r4, output [4:0] y_r5, output [7:0] y_r6);
  wire ri = ~rst_n;
  wire [2:0] o00, z00; ck201_c0 u00 (.ck(clk), .r(rst), .en(a), .x(e), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck201_c0 u01 (.ck(clk), .r(rst_n), .en(b), .x(((b + o00) ^ 6)), .o(o01), .z(z01));
  reg [4:0] r0;
  always @(posedge clk) if (a) r0[0:0] <= ((8'd123 | z00) < (e == e));
  always @(negedge ck2) if (b) r0[4:1] <= ((o01 + z00) | (d | o01));
  reg [4:0] r1 = 16;
  always @(posedge clk or posedge ri) if (ri) r1 <= 5'd28; else case ({a, b}) 0: r1 <= ~((o00 & e)); 1: r1 <= (e | ~(1)); 3: r1 <= ~r1; endcase
  reg [4:0] r2;
  always @(posedge clk) if (b) r2 <= r1;
  reg [7:0] r3 = 252;
  always @(posedge clk) if (rst & 1'b1) r3 <= 8'd196; else if (a) r3 <= (z00 == e);
  reg [7:0] r4;
  always @(negedge clk or negedge rst_n) if (rst_n == 0) r4 <= 8'd180; else begin if (a) r4 <= (z00 < (o01 == z01)); else if (b) r4 <= r4 + 1; end
  reg [4:0] r5;
  always @(posedge clk) r5[3:0] <= ((o01 >> 1) ^ (d & 7));
  always @(posedge ck2) if (b) r5[4:4] <= z00;
  reg [7:0] r6 = 240;
  always @(negedge ck2, posedge ri) if (ri == 1) r6 <= 8'd21; else r6 <= (1 & r4);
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
  assign y_r6 = r6;
endmodule
