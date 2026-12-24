module ck10_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 1;
  always @(posedge ck or posedge r) if (r) o <= 6; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck10_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 5;
  always @(negedge ck or posedge r) if (r) o <= 2; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck10(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [7:0] y_r1, output [4:0] y_r2, output [15:0] y_r3, output [3:0] y_r4, output [4:0] y_r5, output [3:0] y_r6, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck10_c0 u00 (.ck(clk), .r(rst), .en(b), .x({e, a}), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck10_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x(e), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck10_c1 u10 (.ck(clk), .r(rst), .en(1'b1), .x(o01), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck10_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x(((b ^ o01) ^ (d ? d : b))), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(negedge ck2) if (rst == 1'b1) r0 <= 1'd1; else begin if (a) r0 <= (z10 < {o00, o00}); else if (b) r0 <= r0 + 1; end
  reg [7:0] r1 = 137;
  always @(posedge ck2) if (~rj) r1 <= 8'd99; else case ({a, b}) 0: r1 <= 5; 1: r1 <= ((e >> 1) ^ (z10 & z11)); 3: r1 <= ~r1; endcase
  reg [4:0] r2 = 28;
  always @(posedge ck2) begin if (a) r2[2:0] <= (z00 + e); if (b) r2[4:3] <= ({o01, r0} | {z10, z01}); end
  reg [15:0] r3;
  always @(negedge rj, posedge ck2) if (!rj) r3 <= 16'd33870; else begin if (a) r3 <= ((z01 & d) ^ {d, r0}); else if (b) r3 <= r3 + 1; end
  reg [3:0] r4;
  always @(negedge clk) begin if (a) r4 <= (c ^ (a == 9)); else if (b) r4 <= r4 + 1; end
  reg [4:0] r5 = 18;
  always @(negedge clk) begin if (b) r5[2:0] <= (r2 | (b >> 1)); if (b) r5[4:3] <= ((z11 + 4'd7) ^ r0); end
  reg [3:0] r6 = 0;
  always @(negedge clk) begin r6[2:0] <= o10; if (b) r6[3:3] <= (z11 & b); end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= r0; always @(posedge ck2) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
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
  assign y_r6 = r6;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
