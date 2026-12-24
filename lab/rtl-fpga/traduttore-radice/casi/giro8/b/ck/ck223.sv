module ck223_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 1;
  always @(negedge ck or negedge r) if (!r) o <= 3; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck223_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 175;
  always @(posedge ck or negedge r) if (!r) o <= 59; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck223(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [7:0] y_r1, output [3:0] y_r2, output [4:0] y_r3, output [7:0] y_r4);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck223_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(((b - 4'd13) + (8'd196 - c))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck223_c0 u01 (.ck(clk), .r(rst), .en(a), .x(d), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck223_c1 u10 (.ck(clk), .r(rst), .en(1'b1), .x(((8'd20 ? z01 : z01) & 4'd13)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck223_c1 #(3) u11 (.ck(ck2), .r(rst_n), .en(a), .x(((z01 >> 1) ^ (1 < o01))), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(negedge clk) if (!rst_n) r0 <= 4'd7; else if (b) r0 <= (z11 + ~(z11));
  reg [7:0] r1;
  always @(posedge clk) r1 <= (a + (1'd0 ? 1'd0 : z00));
  reg [3:0] r2 = 7;
  always @(posedge rst or posedge clk) if (rst) r2 <= 4'd8; else case (c[1:0]) 0: r2 <= (b - (c - z01)); 1: r2 <= r1; 3: r2 <= ~r2; endcase
  reg [4:0] r3;
  always @(posedge rst or posedge clk) if (rst & 1'b1) r3 <= 5'd24; else r3 <= (~(c) < (d < r0));
  reg [7:0] r4 = 29;
  always @(negedge ck2) r4 <= c;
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
endmodule
