module ck213_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 15; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck213_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 69; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck213(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [15:0] y_r0, output [15:0] y_r1, output [0:0] y_r2, output [3:0] y_r3, output [7:0] y_mq);
  wire [7:0] o00, z00; ck213_c0 u00 (.ck(clk), .r(rst_n), .en(a), .x(b), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck213_c0 u01 (.ck(clk), .r(rst), .en(b), .x(~(o00)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck213_c1 u10 (.ck(ck2), .r(rst), .en(a), .x(c), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck213_c1 #(3) u11 (.ck(clk), .r(rst), .en(1'b1), .x(((z10 < c) == (e + z01))), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(posedge clk, negedge rst_n) if (!rst_n) r0 <= 16'd17193; else begin if (a) r0 <= o01; else if (b) r0 <= r0 + 1; end
  reg [15:0] r1;
  always @(negedge clk or negedge rst_n) if (!rst_n || 1'b0) r1 <= 16'd55389; else if (a) r1 <= ((o00 + z10) + r0);
  reg [0:0] r2;
  always @(posedge clk) r2 <= (o11 + (z00 == d));
  reg [3:0] r3;
  always @(posedge clk) if (rst_n == 0) r3 <= 4'd0; else if (b) r3 <= (o10 & (o01 | r0));
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ((r3 | a) ? {o10, r1} : (r0 == c)); always @(posedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
