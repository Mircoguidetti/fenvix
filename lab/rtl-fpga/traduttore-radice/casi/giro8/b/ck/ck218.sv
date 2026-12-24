module ck218_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck218_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 1; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck218(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [7:0] y_r1, output [0:0] y_r2, output [7:0] y_r3, output [15:0] y_r4, output [7:0] y_mq);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [7:0] o00, z00; ck218_c0 u00 (.ck(clk), .r(rst), .en(1'b1), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck218_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(b), .x(((o00 >> 1) & d)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck218_c1 u10 (.ck(clk), .r(rst), .en(1'b1), .x((z01 ? (o00 < 4) : 4'd4)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck218_c1 u11 (.ck(ck2), .r(rst), .en(a), .x(a), .o(o11), .z(z11));
  reg [0:0] r0 = 0;
  always @(negedge ck2) if (ri) r0 <= 1'd1; else begin if (a) r0 <= ((o00 & o01) | o10); else if (b) r0 <= r0 + 1; end
  reg [7:0] r1;
  always @(negedge rst_n or posedge ck2) if (rst_n == 0) r1 <= 8'd2; else begin if (a) r1 <= (c - (o01 >> 1)); else if (b) r1 <= r1 + 1; end
  reg [0:0] r2;
  initial r2 = 1;
  always @(posedge clk) if (a) r2 <= z00;
  reg [7:0] r3;
  always @(posedge clk) if (rst) r3 <= 8'd55; else if (b) r3 <= a;
  reg [15:0] r4;
  always @(negedge clk) if (rst & 1'b1) r4 <= 16'd60509; else case (c[1:0]) 0: r4 <= (~(o11) + (z11 < z11)); 1: r4 <= e; 3: r4 <= ~r4; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= 2; always @(posedge clk) mq <= m[c[3:2]];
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
