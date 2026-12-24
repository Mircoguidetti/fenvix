module ck107_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 68; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck107(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [15:0] y_r0, output [15:0] y_r1, output [15:0] y_r2, output [7:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~(rst_n);
  wire rk = rst;
  wire [7:0] o00, z00; ck107_c0 u00 (.ck(ck2), .r(rst), .en(b), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck107_c0 u01 (.ck(ck2), .r(rst_n), .en(b), .x((o00 ? (o00 ? o00 : a) : {a, b})), .o(o01), .z(z01));
  reg [15:0] r0 = 38860;
  always @(posedge ck2, posedge rk) if (rk) r0 <= 16'd24447; else r0 <= r0;
  reg [15:0] r1;
  always @(negedge clk) if (rst != 0) r1 <= 16'd42769; else if (b) r1 <= ((d == r0) ^ (r1 == r1));
  reg [15:0] r2;
  always @(posedge clk) begin if (a) r2 <= ((z00 == o01) ? o00 : (z01 | d)); else if (b) r2 <= r2 + 1; end
  reg [7:0] r3 = 56;
  always @(negedge clk or negedge rst_n) if (rst_n == 0) r3 <= 8'd198; else case ({a, b}) 0: r3 <= ((e ? z00 : 7) ^ (r0 < 1)); 1: r3 <= b; 3: r3 <= ~r3; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((8'd184 - e) | ~z01); always @(posedge ck2) mq <= m[c[3:2]];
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
