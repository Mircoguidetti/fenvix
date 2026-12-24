module ck204_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck204_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 2; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck204(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [7:0] y_r1, output [4:0] y_r2, output [7:0] y_r3, output [15:0] y_r4);
  wire [2:0] o00, z00; ck204_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(b), .x(b), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck204_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(a), .x(((1 - a) < (o00 | e))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck204_c1 #(3) u10 (.ck(clk), .r(rst), .en(a), .x(((4'd0 | c) == d)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck204_c1 u11 (.ck(clk), .r(rst_n), .en(a), .x(((e + z00) + a)), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(posedge rst or posedge ck2) if (rst & 1'b1) r0 <= 1'd1; else if (a) r0 <= e;
  reg [7:0] r1;
  always @(posedge rst, posedge clk) if (rst != 0) r1 <= 8'd139; else if (a) r1 <= (~(a) + 9);
  reg [4:0] r2 = 13;
  always @(posedge rst, posedge clk) if (rst != 0) r2 <= 5'd14; else case (c[1:0]) 0: r2 <= (o01 < (r1 | e)); 1: r2 <= ((z01 >> 1) < (a < r1)); 3: r2 <= ~r2; endcase
  reg [7:0] r3;
  always @(posedge clk) if (rst == 1'b1) r3 <= 8'd88; else r3 <= ~(~(o00));
  reg [15:0] r4;
  always @(posedge ck2) case (c[1:0]) 0: r4 <= ((o10 >> 1) >> 1); 1: r4 <= ((b ^ e) < (r2 ^ o00)); 3: r4 <= ~r4; endcase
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
