module ck211_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 3;
  always @(posedge ck or posedge r) if (r) o <= 6; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck211(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [3:0] y_r0, output [15:0] y_r1, output [4:0] y_r2, output [3:0] y_r3, output [15:0] y_r4, output [4:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire rk = rst;
  wire [2:0] o00, z00; ck211_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x(b), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck211_c0 u01 (.ck(clk), .r(rst_n), .en(b), .x(z00), .o(o01), .z(z01));
  reg [3:0] r0;
  always @(negedge clk) case ({a, b}) 0: r0 <= o00; 1: r0 <= c; 3: r0 <= ~r0; endcase
  reg [15:0] r1 = 34788;
  always @(posedge clk, posedge rst) if (rst != 0) r1 <= 16'd44662; else r1 <= ((z01 + r1) & o01);
  reg [4:0] r2 = 20;
  always @(posedge rst or posedge ck2) if (rst) r2 <= 5'd22; else if (a) r2 <= (r2 & ~(a));
  reg [3:0] r3;
  always @(negedge ck2) begin if (a) r3 <= ((8'd114 < d) ^ (e | r2)); else if (b) r3 <= r3 + 1; end
  reg [15:0] r4 = 13478;
  always @(posedge rst or negedge ck2) if (rst) r4 <= 16'd43063; else r4 <= ((r0 ? 8 : z00) ? (8'd186 == c) : (o01 < b));
  reg [4:0] r5;
  always @(posedge clk, negedge rst_n) if (rst_n == 1'b0) r5 <= 5'd29; else begin if (a) r5 <= ((e + 6) & r1); else if (b) r5 <= r5 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ((r1 & o01) ? (o01 - 6) : {r2, c}); always @(posedge ck2) mq <= m[c[3:2]];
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
  assign y_r5 = r5;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
