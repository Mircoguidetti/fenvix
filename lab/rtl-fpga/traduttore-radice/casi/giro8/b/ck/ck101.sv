module ck101_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 16; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck101(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [3:0] y_r0, output [3:0] y_r1, output [15:0] y_r2, output [0:0] y_r3, output [15:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire [7:0] o00, z00; ck101_c0 u00 (.ck(ck2), .r(rst_n), .en(1'b1), .x((5 | ~d)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck101_c0 u01 (.ck(clk), .r(rst), .en(a), .x((z00 ^ (a ^ e))), .o(o01), .z(z01));
  reg [3:0] r0 = 7;
  always @(negedge ck2, negedge rst_n) begin if (a) r0 <= ((a >> 1) < c); if (rst_n == 0) r0 <= 4'd7; end
  reg [3:0] r1 = 14;
  always @(posedge ck2) begin if (a) r1 <= (c == (c >> 1)); else if (b) r1 <= r1 + 1; end
  reg [15:0] r2 = 5860;
  always @(negedge ck2) begin if (a) r2 <= 1; else if (b) r2 <= r2 + 1; end
  reg [0:0] r3 = 1;
  always @(posedge clk or negedge rst_n) if (rst_n == 1'b0) r3 <= 1'd1; else begin if (a) r3 <= ~e; else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  initial r4 = 56511;
  always @(negedge clk, negedge rst_n) if (rst_n == 1'b0) r4 <= 16'd3130; else r4 <= ((r2 >> 1) - (b | z00));
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (6 < r2); always @(posedge clk) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
