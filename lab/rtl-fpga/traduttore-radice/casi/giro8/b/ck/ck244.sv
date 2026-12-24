module ck244_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck244_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 99;
  always @(posedge ck or negedge r) if (!r) o <= 19; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck244(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [4:0] y_r3, output [4:0] y_r4, output [7:0] y_r5);
  wire ri = ~rst_n;
  wire rk = rst;
  wire [7:0] o00, z00; ck244_c0 u00 (.ck(ck2), .r(rst), .en(a), .x(d), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck244_c0 u01 (.ck(ck2), .r(rst_n), .en(b), .x(((d ? c : o00) == ~(e))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck244_c1 u10 (.ck(ck2), .r(rst), .en(b), .x(a), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck244_c1 u11 (.ck(ck2), .r(rst_n), .en(a), .x(((e < o10) ? (z00 ? o10 : 7) : (o10 + 7))), .o(o11), .z(z11));
  reg [0:0] r0 = 1;
  always @(posedge clk, negedge rst_n) if (rst_n == 0) r0 <= 1'd0; else if (b) r0 <= o10;
  reg [0:0] r1;
  always @(posedge ck2) if (rk) r1 <= 1'd1; else r1 <= ((5 < o10) < ~(o10));
  reg [0:0] r2;
  always @(posedge rk, posedge clk) if (rk) r2 <= 1'd0; else r2 <= (e ^ o11);
  reg [4:0] r3 = 26;
  always @(posedge clk) if (!rst_n) r3 <= 5'd2; else r3 <= ((o11 ? z10 : z10) + (c == r0));
  reg [4:0] r4;
  always @(posedge clk) case ({a, b}) 0: r4 <= ((5 - 1'd1) ? (d == r2) : r0); 1: r4 <= d; 3: r4 <= ~r4; endcase
  reg [7:0] r5 = 180;
  always @(posedge clk) begin if (a) r5 <= ((r1 - e) | (z00 == 8'd221)); else if (b) r5 <= r5 + 1; end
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
endmodule
