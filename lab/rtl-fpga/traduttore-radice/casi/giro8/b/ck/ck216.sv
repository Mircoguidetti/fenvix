module ck216_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 6; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck216(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [3:0] y_r0, output [3:0] y_r1, output [3:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [15:0] y_r5);
  wire [2:0] o00, z00; ck216_c0 u00 (.ck(clk), .r(rst), .en(1'b1), .x(c), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck216_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(a), .x(c), .o(o01), .z(z01));
  reg [3:0] r0;
  always @(posedge rst or negedge clk) if (rst) r0 <= 4'd6; else begin if (a) r0 <= (z01 + z01); else if (b) r0 <= r0 + 1; end
  reg [3:0] r1 = 9;
  always @(posedge clk) if (a) r1[0:0] <= ((8'd209 + 4'd14) - c);
  always @(posedge ck2) r1[3:1] <= a;
  reg [3:0] r2;
  always @(negedge clk) if (~rst_n) r2 <= 4'd11; else begin if (a) r2 <= ((r0 < d) == (d | o01)); else if (b) r2 <= r2 + 1; end
  reg [7:0] r3;
  always @(posedge rst or posedge ck2) if (rst) r3 <= 8'd69; else if (b) r3 <= (z00 < r0);
  reg [3:0] r4;
  always @(negedge clk) if (rst_n == 0) r4 <= 4'd14; else case ({a, b}) 0: r4 <= 0; 1: r4 <= {r0, z00}; 3: r4 <= ~r4; endcase
  reg [15:0] r5 = 55771;
  always @(posedge clk, posedge rst) if (rst == 1'b1) r5 <= 16'd15494; else r5 <= {r1, a};
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_r5 = r5;
endmodule
