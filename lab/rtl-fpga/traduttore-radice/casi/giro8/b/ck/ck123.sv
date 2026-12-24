module ck123_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 5; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck123_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 4;
  always @(negedge ck or negedge r) if (!r) o <= 3; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck123(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [3:0] y_r1, output [3:0] y_r2, output [15:0] y_r3, output [0:0] y_r4, output [3:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire rk = rst;
  wire [2:0] o00, z00; ck123_c0 u00 (.ck(clk), .r(rst), .en(1'b1), .x(~e), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck123_c0 u01 (.ck(clk), .r(rst), .en(b), .x(({z00, o00} == (a - b))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck123_c1 u10 (.ck(clk), .r(rst), .en(1'b1), .x(((z00 - d) ? (8'd162 < z00) : a)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck123_c1 #(3) u11 (.ck(clk), .r(rst), .en(a), .x(1'd0), .o(o11), .z(z11));
  reg [15:0] r0;
  initial r0 = 46390;
  always @(posedge clk) r0 <= {z10, z00};
  reg [3:0] r1 = 3;
  always @(negedge ck2) if (rk) r1 <= 4'd2; else r1 <= ((o11 < d) ? (o00 & b) : e);
  reg [3:0] r2 = 5;
  always @(posedge ck2 or posedge rk) if (rk) r2 <= 4'd5; else r2 <= z11;
  reg [15:0] r3 = 42371;
  always @(posedge ck2) if (!rst_n || 1'b0) r3 <= 16'd50639; else if (b) r3 <= ((r1 >> 1) - o01);
  reg [0:0] r4 = 1;
  always @(posedge clk) if (rk) r4 <= 1'd1; else if (b) r4 <= (d == z00);
  reg [3:0] r5;
  always @(posedge clk or negedge rst_n) if (!rst_n || 1'b0) r5 <= 4'd14; else case ({a, b}) 0: r5 <= z11; 1: r5 <= z11; 3: r5 <= ~r5; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= (~d + (r1 < z00)); always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
