module ck242_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 3;
  always @(posedge ck or posedge r) if (r) o <= 6; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck242_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 135;
  always @(posedge ck or posedge r) if (r) o <= 175; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck242(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [15:0] y_r1, output [7:0] y_r2, output [15:0] y_r3, output [15:0] y_r4, output [15:0] y_r5);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck242_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(1'b1), .x(((6 == e) & a)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck242_c0 u01 (.ck(clk), .r(rst_n), .en(a), .x(~((a - e))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck242_c1 u10 (.ck(ck2), .r(rst), .en(a), .x(((o00 + d) | 8'd66)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck242_c1 u11 (.ck(ck2), .r(rst), .en(b), .x(c), .o(o11), .z(z11));
  reg [3:0] r0;
  initial r0 = 12;
  always @(negedge rst_n or posedge clk) if (~rst_n) r0 <= 4'd13; else if (b) r0 <= z00;
  reg [15:0] r1;
  always @(posedge clk) if (b) r1 <= ((d ^ o11) == (o01 & z00));
  reg [7:0] r2;
  always @(negedge clk) case ({a, b}) 0: r2 <= (4'd8 ? (r0 ^ 8'd17) : {e, c}); 1: r2 <= ((o01 - c) | (d + o01)); 3: r2 <= ~r2; endcase
  reg [15:0] r3;
  always @(posedge clk) r3 <= (c - (e ^ z11));
  reg [15:0] r4;
  always @(posedge clk) r4 <= ((r0 + c) ^ r0);
  reg [15:0] r5;
  always @(posedge clk) if (~rj) r5 <= 16'd62703; else begin if (a) r5 <= (8'd227 ^ r2); else if (b) r5 <= r5 + 1; end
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
