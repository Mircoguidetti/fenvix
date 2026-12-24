module ck227_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 205; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck227_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 14;
  always @(posedge ck or posedge r) if (r) o <= 135; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck227(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [15:0] y_r3, output [0:0] y_r4);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck227_c0 u00 (.ck(clk), .r(rst_n), .en(b), .x(c), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck227_c0 u01 (.ck(ck2), .r(rst), .en(a), .x(({z00, a} == 6)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck227_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(1'b1), .x(({z01, z00} + (1'd0 - o00))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck227_c1 #(3) u11 (.ck(ck2), .r(rst_n), .en(a), .x(((z10 < 4'd5) < (e == z10))), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(negedge clk) if (!rst_n) r0 <= 1'd1; else r0 <= (~(z10) & (b == 1));
  reg [3:0] r1 = 1;
  always @(posedge clk) begin if (a) r1 <= ~((z11 ^ z10)); else if (b) r1 <= r1 + 1; end
  reg [4:0] r2 = 5;
  always @(posedge ck2) case ({a, b}) 0: r2 <= o11; 1: r2 <= {r0, b}; 3: r2 <= ~r2; endcase
  reg [15:0] r3;
  always @(negedge rst_n, posedge clk) if (!rst_n) r3 <= 16'd15184; else case ({a, b}) 0: r3 <= c; 1: r3 <= r2; 3: r3 <= ~r3; endcase
  reg [0:0] r4 = 0;
  always @(negedge clk or posedge rst) if (rst != 0) r4 <= 1'd0; else if (a) r4 <= (r2 ^ (z00 + r2));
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
