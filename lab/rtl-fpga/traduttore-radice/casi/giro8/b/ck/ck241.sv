module ck241_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck241_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 7; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck241(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [4:0] y_r1, output [4:0] y_r2, output [0:0] y_r3, output [15:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck241_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(b), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck241_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x(b), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck241_c1 #(3) u10 (.ck(ck2), .r(rst), .en(1'b1), .x(((4'd5 & d) == z01)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck241_c1 u11 (.ck(clk), .r(rst_n), .en(1'b1), .x((d >> 1)), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(posedge ck2) begin if (a) r0 <= z11; else if (b) r0 <= r0 + 1; end
  reg [4:0] r1;
  always @(negedge rj or posedge ck2) if (~rj) r1 <= 5'd30; else if (b) r1 <= ((z01 - z11) | (4 - c));
  reg [4:0] r2;
  always @(negedge clk) if (!rj) r2 <= 5'd2; else case (c[1:0]) 0: r2 <= ((o00 < r0) + (d & o11)); 1: r2 <= r1; 3: r2 <= ~r2; endcase
  reg [0:0] r3;
  always @(posedge ck2, posedge rst) if (rst == 1'b1) r3 <= 1'd0; else begin if (a) r3 <= ((r1 ^ c) - z11); else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  always @(negedge ck2) if (rst) r4 <= 16'd38079; else case (c[1:0]) 0: r4 <= r3; 1: r4 <= z00; 3: r4 <= ~r4; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((r0 ^ d) + r3); always @(posedge clk) mq <= m[c[3:2]];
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
