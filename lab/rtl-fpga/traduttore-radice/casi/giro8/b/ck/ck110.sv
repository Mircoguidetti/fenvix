module ck110_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 6;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck110_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 255; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck110(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [3:0] y_r1, output [3:0] y_r2, output [0:0] y_r3);
  wire [2:0] o00, z00; ck110_c0 u00 (.ck(ck2), .r(rst_n), .en(a), .x(d), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck110_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(((a - 3) + 6)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck110_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(a), .x(((8'd166 | d) - o01)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck110_c1 #(3) u11 (.ck(ck2), .r(rst_n), .en(1'b1), .x((~d >> 1)), .o(o11), .z(z11));
  reg [4:0] r0 = 17;
  always @(negedge clk) if (rst == 1'b1) r0 <= 5'd12; else if (a) r0 <= ((b + d) - {e, o01});
  reg [3:0] r1;
  initial r1 = 4;
  always @(negedge clk) if (b) r1 <= ((z11 | b) == e);
  reg [3:0] r2;
  always @(posedge clk) if (b) r2 <= d;
  reg [0:0] r3;
  initial r3 = 0;
  always @(negedge clk or negedge rst_n) if (~rst_n) r3 <= 1'd0; else case (c[1:0]) 0: r3 <= ((z01 >> 1) - o11); 1: r3 <= ((a >> 1) + 8'd195); 3: r3 <= ~r3; endcase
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
endmodule
