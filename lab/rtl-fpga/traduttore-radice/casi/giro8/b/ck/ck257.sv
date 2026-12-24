module ck257_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 5; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck257_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 4;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck257(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [3:0] y_r0, output [15:0] y_r1, output [3:0] y_r2, output [15:0] y_r3, output [3:0] y_r4, output [4:0] y_r5, output [7:0] y_mq);
  wire ri = ~(rst_n);
  wire [2:0] o00, z00; ck257_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(a), .x(e), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck257_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x((d == (d == z00))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck257_c1 u10 (.ck(ck2), .r(rst_n), .en(1'b1), .x(((4'd1 ? z01 : d) ? d : (z00 - z01))), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck257_c1 #(3) u11 (.ck(ck2), .r(rst_n), .en(a), .x(((c < z01) >> 1)), .o(o11), .z(z11));
  reg [3:0] r0 = 14;
  always @(posedge ck2) r0 <= ((e ^ a) < (c | 1));
  reg [15:0] r1 = 62256;
  always @(negedge rst_n or posedge ck2) if (!rst_n) r1 <= 16'd45533; else begin if (a) r1 <= ~(c); else if (b) r1 <= r1 + 1; end
  reg [3:0] r2;
  always @(posedge clk) if (rst) r2 <= 4'd7; else begin if (a) r2 <= 6; else if (b) r2 <= r2 + 1; end
  reg [15:0] r3;
  always @(posedge clk) if (ri == 1) r3 <= 16'd39466; else if (b) r3 <= (o00 - (a - z01));
  reg [3:0] r4;
  always @(posedge clk) if (rst == 1'b1) r4 <= 4'd11; else r4 <= {d, z01};
  reg [4:0] r5;
  always @(posedge clk) r5 <= o01;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= o11; always @(posedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
