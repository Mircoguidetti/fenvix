module ck121_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 2; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck121(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [0:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [3:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck121_c0 u00 (.ck(ck2), .r(rst_n), .en(a), .x((d & 7)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck121_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x(c), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(posedge clk or posedge rst) if (rst & 1'b1) r0 <= 1'd1; else begin if (a) r0 <= (z00 + (8 | 5)); else if (b) r0 <= r0 + 1; end
  reg [4:0] r1;
  always @(negedge ck2) if (ri) r1 <= 5'd3; else if (b) r1 <= ((d - o00) == (r1 >> 1));
  reg [3:0] r2;
  always @(negedge clk) if (b) r2 <= ((z01 >> 1) | b);
  reg [3:0] r3;
  initial r3 = 12;
  always @(posedge clk) if (ri) r3 <= 4'd9; else begin if (a) r3 <= (e ^ {r1, a}); else if (b) r3 <= r3 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= (z00 < (z01 ^ o00)); always @(posedge ck2) mq <= m[c[3:2]];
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
