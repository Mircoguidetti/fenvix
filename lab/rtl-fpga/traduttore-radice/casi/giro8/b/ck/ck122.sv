module ck122_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 138; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck122(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [4:0] y_r0, output [7:0] y_r1, output [3:0] y_r2, output [0:0] y_r3, output [0:0] y_r4, output [3:0] y_r5, output [7:0] y_r6, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [7:0] o00, z00; ck122_c0 #(3) u00 (.ck(ck2), .r(rst), .en(b), .x(((a | 1'd0) == ~c)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck122_c0 u01 (.ck(ck2), .r(rst), .en(a), .x(((1'd1 & o00) ? b : (b ^ e))), .o(o01), .z(z01));
  reg [4:0] r0;
  always @(posedge ck2) if (rst & 1'b1) r0 <= 5'd27; else if (b) r0 <= ((o00 ^ b) >> 1);
  reg [7:0] r1;
  always @(posedge clk or posedge ri) if (ri == 1) r1 <= 8'd98; else if (a) r1 <= (z01 + r0);
  reg [3:0] r2;
  always @(negedge ck2 or negedge rst_n) if (!rst_n || 1'b0) r2 <= 4'd4; else begin if (a) r2 <= 7; else if (b) r2 <= r2 + 1; end
  reg [0:0] r3;
  always @(posedge ri, posedge clk) if (ri) r3 <= 1'd1; else if (a) r3 <= 5;
  reg [0:0] r4;
  initial r4 = 1;
  always @(posedge ck2) r4 <= ((b - r3) ^ (z01 + b));
  reg [3:0] r5 = 6;
  always @(negedge clk, posedge ri) begin r5 <= (z00 + (1'd1 - r2)); if (ri == 1) r5 <= 4'd7; end
  reg [7:0] r6;
  always @(posedge rst or posedge clk) if (rst) r6 <= 8'd240; else if (a) r6 <= (~r2 - {r1, r3});
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= r0; always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_r6 = r6;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
