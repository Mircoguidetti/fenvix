module ck225_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 55;
  always @(negedge ck or negedge r) if (!r) o <= 84; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck225_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck225(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [0:0] y_r1, output [15:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [3:0] y_r5);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck225_c0 #(3) u00 (.ck(ck2), .r(rst), .en(1'b1), .x((~(d) < c)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck225_c0 u01 (.ck(clk), .r(rst), .en(a), .x((~(3) ^ (1'd0 + 5))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck225_c1 u10 (.ck(clk), .r(rst), .en(a), .x((c & 4'd8)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck225_c1 #(3) u11 (.ck(ck2), .r(rst), .en(a), .x(z10), .o(o11), .z(z11));
  reg [15:0] r0 = 43024;
  always @(posedge ck2) if (b) r0 <= (~(o10) < {z11, o01});
  reg [0:0] r1 = 0;
  always @(posedge ck2, posedge rst) if (rst) r1 <= 1'd0; else r1 <= ~(z00);
  reg [15:0] r2;
  always @(posedge clk, posedge rk) if (rk) r2 <= 16'd50429; else r2 <= (r2 ? (z11 + c) : (z00 == r0));
  reg [7:0] r3;
  always @(negedge rj, posedge clk) if (!rj) r3 <= 8'd213; else case ({a, b}) 0: r3 <= ({r1, z10} >> 1); 1: r3 <= ((o10 == e) | (z01 < r0)); 3: r3 <= ~r3; endcase
  reg [3:0] r4 = 7;
  always @(posedge clk or posedge rst) if (rst) r4 <= 4'd6; else begin if (a) r4 <= ((o11 | r0) >> 1); else if (b) r4 <= r4 + 1; end
  reg [3:0] r5;
  always @(posedge clk) if (rk) r5 <= 4'd7; else case (c[1:0]) 0: r5 <= (d == r4); 1: r5 <= ((z11 < d) - (e | z11)); 3: r5 <= ~r5; endcase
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
