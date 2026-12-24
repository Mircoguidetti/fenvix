module ck231_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 210; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck231_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 189;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck231(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [15:0] y_r3, output [0:0] y_r4, output [3:0] y_r5, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck231_c0 u00 (.ck(clk), .r(rst_n), .en(b), .x(((2 < 6) | a)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck231_c0 u01 (.ck(clk), .r(rst), .en(b), .x(b), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck231_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(b), .x(e), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck231_c1 #(3) u11 (.ck(ck2), .r(rst), .en(1'b1), .x(a), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(negedge ck2 or negedge rst_n) if (~rst_n) r0 <= 4'd9; else if (b) r0 <= (~(c) + (a == 4'd7));
  reg [0:0] r1 = 0;
  always @(negedge rj, negedge clk) if (~rj) r1 <= 1'd1; else if (b) r1 <= 9;
  reg [0:0] r2 = 0;
  always @(posedge clk) if (rst_n == 0) r2 <= 1'd0; else begin if (a) r2 <= ((z00 | z11) | z10); else if (b) r2 <= r2 + 1; end
  reg [15:0] r3 = 46981;
  always @(negedge rst_n, posedge clk) if (!rst_n) r3 <= 16'd11238; else begin if (a) r3 <= o01; else if (b) r3 <= r3 + 1; end
  reg [0:0] r4;
  always @(posedge rst or posedge clk) if (rst & 1'b1) r4 <= 1'd0; else begin if (a) r4 <= e; else if (b) r4 <= r4 + 1; end
  reg [3:0] r5;
  always @(posedge clk or negedge rst_n) if (!rst_n || 1'b0) r5 <= 4'd2; else case ({a, b}) 0: r5 <= z00; 1: r5 <= b; 3: r5 <= ~r5; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((c == c) & a); always @(posedge clk) mq <= m[c[3:2]];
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
endmodule
