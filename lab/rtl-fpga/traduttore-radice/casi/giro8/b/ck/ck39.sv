module ck39_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 215;
  always @(posedge ck or posedge r) if (r) o <= 209; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck39_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 6; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck39(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [7:0] y_r0, output [7:0] y_r1, output [15:0] y_r2, output [4:0] y_r3, output [15:0] y_r4, output [7:0] y_r5);
  wire ri = rst_n == 0;
  wire [7:0] o00, z00; ck39_c0 u00 (.ck(clk), .r(rst), .en(b), .x((a < {c, c})), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck39_c0 #(3) u01 (.ck(ck2), .r(rst), .en(b), .x(({o00, e} + (a ^ a))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck39_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(1'b1), .x(~o00), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck39_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x(o01), .o(o11), .z(z11));
  reg [7:0] r0;
  initial r0 = 234;
  always @(negedge clk) if (a) r0 <= ((z01 + o11) ? z11 : (c - o00));
  reg [7:0] r1 = 209;
  always @(posedge clk) begin if (a) r1[0:0] <= z10; r1[7:1] <= ((b & e) ^ (o10 >> 1)); end
  reg [15:0] r2 = 11050;
  always @(posedge rst or negedge ck2) if (rst === 1'b1) r2 <= 16'd30745; else if (b) r2 <= (o10 ? (r1 & 8'd140) : d);
  reg [4:0] r3 = 7;
  always @(posedge clk) begin if (b) r3[2:0] <= z00; r3[4:3] <= ((a ^ z01) ^ (o11 + d)); end
  reg [15:0] r4 = 26437;
  always @(posedge clk) case (c[1:0]) 0: r4 <= 0; 1: r4 <= {r1, e}; 3: r4 <= ~r4; endcase
  reg [7:0] r5 = 181;
  always @(posedge clk) r5[2:0] <= (o01 + z01);
  always @(posedge clk) if (a) r5[7:3] <= o11;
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
  assign y_r5 = r5;
endmodule
