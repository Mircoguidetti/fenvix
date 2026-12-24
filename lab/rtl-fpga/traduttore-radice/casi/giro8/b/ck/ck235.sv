module ck235_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 136;
  always @(negedge ck or negedge r) if (!r) o <= 238; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck235_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 211;
  always @(posedge ck or negedge r) if (!r) o <= 67; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck235(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [7:0] y_r1, output [7:0] y_r2, output [15:0] y_r3);
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck235_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x(((3 ? 4'd14 : a) >> 1)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck235_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(1'b1), .x((c & e)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck235_c1 #(3) u10 (.ck(clk), .r(rst), .en(a), .x(z01), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck235_c1 u11 (.ck(clk), .r(rst), .en(1'b1), .x((~(c) | (o01 >> 1))), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(negedge clk) if (rst != 0) r0 <= 1'd1; else begin if (a) r0 <= z01; else if (b) r0 <= r0 + 1; end
  reg [7:0] r1;
  always @(posedge rst or negedge clk) if (rst & 1'b1) r1 <= 8'd45; else case ({a, b}) 0: r1 <= ~(d); 1: r1 <= (r0 & (z11 < o00)); 3: r1 <= ~r1; endcase
  reg [7:0] r2 = 149;
  always @(posedge clk) if (a) r2 <= ((a ? c : b) - (z10 ? 6 : e));
  reg [15:0] r3 = 63675;
  always @(posedge clk) if (rst_n == 0) r3 <= 16'd24728; else r3 <= 8'd242;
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
