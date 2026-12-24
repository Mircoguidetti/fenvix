module ck106_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck or posedge r) if (r) o <= 222; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck106(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [4:0] y_r0, output [15:0] y_r1, output [3:0] y_r2, output [4:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire rk = rst;
  wire [7:0] o00, z00; ck106_c0 u00 (.ck(clk), .r(rst), .en(1'b1), .x(4), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck106_c0 u01 (.ck(ck2), .r(rst_n), .en(a), .x(d), .o(o01), .z(z01));
  reg [4:0] r0;
  always @(posedge clk, posedge rst) if (rst & 1'b1) r0 <= 5'd2; else begin if (a) r0 <= {z00, d}; else if (b) r0 <= r0 + 1; end
  reg [15:0] r1;
  always @(negedge ck2) begin if (a) r1[14:0] <= ((o00 - z00) ^ (o00 ^ d)); r1[15:15] <= (a | (z00 == o01)); end
  reg [3:0] r2 = 7;
  always @(negedge ck2) if (a) r2 <= ((o00 < d) == (b ? r0 : z01));
  reg [4:0] r3;
  initial r3 = 23;
  always @(posedge clk) begin if (b) r3[2:0] <= (r1 + (b & z00)); r3[4:3] <= r0; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((z01 & o00) - (o01 == o01)); always @(posedge clk) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
