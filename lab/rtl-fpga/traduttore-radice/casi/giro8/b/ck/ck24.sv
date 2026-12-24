module ck24_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck24(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [15:0] y_r1, output [4:0] y_r2, output [7:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire [7:0] o00, z00; ck24_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x((~b - (d | d))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck24_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(a), .x(z00), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(negedge clk) if (a) r0 <= ((b | a) ? (c ? b : z01) : (8 | o00));
  reg [15:0] r1 = 26391;
  always @(negedge clk) if (a) r1[7:0] <= (4'd11 | d);
  always @(posedge clk) if (a) r1[15:8] <= 5;
  reg [4:0] r2 = 23;
  always @(posedge ck2) begin if (b) r2[0:0] <= z00; r2[4:1] <= ((4'd12 ? 8 : a) - (1 == 8'd70)); end
  reg [7:0] r3;
  always @(posedge ck2) begin if (b) r3[2:0] <= c; if (a) r3[7:3] <= b; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= d; always @(posedge ck2) mq <= m[c[3:2]];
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
