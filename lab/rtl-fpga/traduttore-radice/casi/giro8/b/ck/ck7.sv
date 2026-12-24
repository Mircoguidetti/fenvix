module ck7_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 205; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck7_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 164;
  always @(posedge ck or negedge r) if (!r) o <= 34; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck7(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [0:0] y_r1, output [4:0] y_r2, output [7:0] y_r3, output [7:0] y_r4, output [7:0] y_mq);
  wire ri = ~(rst_n);
  wire [7:0] o00, z00; ck7_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(a), .x((8'd113 & 4'd7)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck7_c0 u01 (.ck(clk), .r(rst), .en(b), .x((e & (d < 5))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck7_c1 u10 (.ck(clk), .r(rst_n), .en(a), .x((~b + (e ? 5 : 8))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck7_c1 u11 (.ck(clk), .r(rst), .en(1'b1), .x(8'd185), .o(o11), .z(z11));
  reg [4:0] r0;
  initial r0 = 25;
  always @(posedge ck2) begin if (a) r0[0:0] <= d; r0[4:1] <= ((o10 | o11) == z01); end
  reg [0:0] r1;
  always @(posedge clk or negedge rst_n) if (rst_n == 1'b0) r1 <= 1'd0; else if (a) r1 <= z00;
  reg [4:0] r2 = 1;
  always @(posedge clk) if (b) r2[0:0] <= d;
  always @(posedge ck2) r2[4:1] <= {z10, o10};
  reg [7:0] r3;
  always @(posedge clk) if (rst == 1'b1) r3 <= 8'd12; else r3 <= ((c + z10) + o00);
  reg [7:0] r4 = 10;
  always @(posedge clk) if (b) r4[2:0] <= (r3 + d);
  always @(negedge ck2) if (b) r4[7:3] <= b;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= r0; always @(posedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
