module ck2_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 1;
  always @(posedge ck or posedge r) if (r) o <= 0; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck2_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck2(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [3:0] y_r3, output [7:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [2:0] o00, z00; ck2_c0 u00 (.ck(ck2), .r(rst), .en(b), .x(((e & a) == (c >> 1))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck2_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x(((b - o00) & a)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck2_c1 u10 (.ck(clk), .r(rst), .en(b), .x(d), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck2_c1 #(3) u11 (.ck(ck2), .r(rst), .en(b), .x(z00), .o(o11), .z(z11));
  reg [15:0] r0;
  initial r0 = 5965;
  always @(negedge ck2) if (b) r0[14:0] <= ((z00 == c) - d);
  always @(negedge clk) if (a) r0[15:15] <= ((a ^ z11) | (z00 ^ o00));
  reg [4:0] r1;
  initial r1 = 3;
  always @(posedge clk) case ({a, b}) 0: r1 <= 6; 1: r1 <= ((4'd3 ? b : o01) >> 1); 3: r1 <= ~r1; endcase
  reg [3:0] r2;
  always @(posedge rst or negedge clk) if (rst != 0) r2 <= 4'd11; else if (b) r2 <= b;
  reg [3:0] r3;
  always @(negedge clk) begin if (a) r3 <= d; else if (b) r3 <= r3 + 1; end
  reg [7:0] r4 = 150;
  always @(negedge clk) if (rst) r4 <= 8'd154; else begin if (a) r4 <= a; else if (b) r4 <= r4 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (1'd1 | (z10 + a)); always @(negedge clk) mq <= m[c[3:2]];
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
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
