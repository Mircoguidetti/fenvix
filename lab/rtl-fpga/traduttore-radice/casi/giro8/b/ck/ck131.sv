module ck131_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 2;
  always @(negedge ck or posedge r) if (r) o <= 4; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck131_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 131;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck131(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [15:0] y_r1, output [7:0] y_r2, output [15:0] y_r3, output [0:0] y_r4, output [3:0] y_r5, output [3:0] y_r6);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck131_c0 u00 (.ck(ck2), .r(rst), .en(b), .x(((b + c) - (0 - c))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck131_c0 u01 (.ck(ck2), .r(rst_n), .en(b), .x(((e == e) >> 1)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck131_c1 u10 (.ck(ck2), .r(rst_n), .en(1'b1), .x((z01 - (o00 >> 1))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck131_c1 u11 (.ck(clk), .r(rst), .en(b), .x(((a >> 1) < o10)), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(posedge clk) if (!rj) r0 <= 4'd8; else case ({a, b}) 0: r0 <= (e - o01); 1: r0 <= ((e < o10) | (o10 | z00)); 3: r0 <= ~r0; endcase
  reg [15:0] r1;
  always @(posedge ck2, negedge rj) if (~rj) r1 <= 16'd4715; else if (a) r1 <= ~~z11;
  reg [7:0] r2;
  always @(posedge clk) if (rst != 0) r2 <= 8'd33; else r2 <= (r2 + (r2 < 8'd6));
  reg [15:0] r3 = 44614;
  always @(posedge clk) if (!rj) r3 <= 16'd62968; else begin if (a) r3 <= ((r2 ^ 6) ^ (r2 == z10)); else if (b) r3 <= r3 + 1; end
  reg [0:0] r4 = 0;
  always @(negedge clk) r4 <= ((o00 < z11) | z00);
  reg [3:0] r5;
  always @(posedge ck2, negedge rst_n) if (~rst_n) r5 <= 4'd8; else begin if (a) r5 <= z00; else if (b) r5 <= r5 + 1; end
  reg [3:0] r6 = 0;
  always @(posedge ri, posedge clk) if (ri) r6 <= 4'd3; else begin if (a) r6 <= r1; else if (b) r6 <= r6 + 1; end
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
endmodule
