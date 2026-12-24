module ck37_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(negedge ck or negedge r) if (!r) o <= 7; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck37_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 18;
  always @(negedge ck or posedge r) if (r) o <= 111; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck37(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [4:0] y_r1, output [0:0] y_r2, output [15:0] y_r3, output [0:0] y_r4, output [15:0] y_r5, output [3:0] y_r6);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck37_c0 u00 (.ck(ck2), .r(rst), .en(a), .x(1'd1), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck37_c0 u01 (.ck(ck2), .r(rst_n), .en(a), .x(((d ^ z00) - (z00 | c))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck37_c1 #(3) u10 (.ck(ck2), .r(rst), .en(a), .x(z01), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck37_c1 #(3) u11 (.ck(ck2), .r(rst), .en(b), .x({c, z00}), .o(o11), .z(z11));
  reg [3:0] r0 = 12;
  always @(negedge ck2) r0 <= a;
  reg [4:0] r1;
  always @(negedge clk, negedge rst_n) begin if (a) r1 <= ({b, o00} < a); if (rst_n == 1'b0) r1 <= 5'd27; end
  reg [0:0] r2 = 0;
  always @(posedge clk or negedge rj) if (~rj) r2 <= 1'd1; else if (a) r2 <= (o10 ^ (z00 & 8'd68));
  reg [15:0] r3;
  always @(posedge rk, posedge clk) begin r3 <= r3; if (rk) r3 <= 16'd1450; end
  reg [0:0] r4 = 1;
  always @(negedge rst_n, posedge clk) begin case ({a, b}) 0: r4 <= (a - (4'd6 - o01)); 1: r4 <= c; 3: r4 <= ~r4; endcase if (rst_n == 1'b0) r4 <= 1'd0; end
  reg [15:0] r5;
  always @(posedge clk, posedge rk) if (rk) r5 <= 16'd53450; else r5 <= ((4'd14 < c) & r5);
  reg [3:0] r6 = 7;
  always @(posedge ck2) if (a) r6[2:0] <= r4;
  always @(posedge clk) r6[3:3] <= z00;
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
