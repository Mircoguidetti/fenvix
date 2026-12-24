module ck132_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 145;
  always @(posedge ck or negedge r) if (!r) o <= 35; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck132_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck132(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [15:0] y_r0, output [3:0] y_r1, output [0:0] y_r2, output [0:0] y_r3);
  wire [7:0] o00, z00; ck132_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x(a), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck132_c0 #(3) u01 (.ck(ck2), .r(rst), .en(b), .x(~(1'd1 & 2)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck132_c1 #(3) u10 (.ck(clk), .r(rst), .en(b), .x(z01), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck132_c1 u11 (.ck(ck2), .r(rst), .en(1'b1), .x(~(d - o10)), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(negedge ck2) if (rst_n == 1'b0) r0 <= 16'd54668; else if (b) r0 <= (c & (z01 ^ 1));
  reg [3:0] r1;
  initial r1 = 7;
  always @(posedge ck2, posedge rst) if (rst) r1 <= 4'd10; else begin if (a) r1 <= ((b ^ o11) ? (o01 >> 1) : (a + z11)); else if (b) r1 <= r1 + 1; end
  reg [0:0] r2;
  always @(negedge ck2) if (b) r2 <= ((c & z11) & 4'd10);
  reg [0:0] r3;
  always @(posedge ck2) if (rst == 1'b1) r3 <= 1'd1; else r3 <= ~c;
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
