module ck124_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 226;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck124(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [15:0] y_r0, output [7:0] y_r1, output [0:0] y_r2, output [3:0] y_r3, output [7:0] y_mq);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [7:0] o00, z00; ck124_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x((a ^ (4'd12 >> 1))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck124_c0 u01 (.ck(clk), .r(rst), .en(b), .x((b | (a ? z00 : d))), .o(o01), .z(z01));
  reg [15:0] r0 = 28842;
  always @(negedge clk) if (!rst_n || 1'b0) r0 <= 16'd1135; else if (a) r0 <= ((b ^ e) ^ (e < c));
  reg [7:0] r1 = 78;
  always @(posedge clk) if (ri) r1 <= 8'd19; else r1 <= (o01 >> 1);
  reg [0:0] r2;
  always @(posedge ri or posedge clk) if (ri) r2 <= 1'd0; else r2 <= ((z01 - r0) ^ 4'd13);
  reg [3:0] r3 = 6;
  always @(negedge clk) if (ri) r3 <= 4'd9; else if (a) r3 <= ((z00 - o00) == c);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= d; always @(posedge ck2) mq <= m[c[3:2]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_mq = mq;
endmodule
