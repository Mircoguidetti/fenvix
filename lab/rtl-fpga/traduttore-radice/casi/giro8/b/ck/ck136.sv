module ck136_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 1; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck136(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [15:0] y_r1, output [15:0] y_r2, output [7:0] y_r3, output [4:0] y_r4);
  wire ri = !rst_n;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck136_c0 u00 (.ck(clk), .r(rst), .en(b), .x(((c >> 1) + {b, d})), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck136_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(b), .x(b), .o(o01), .z(z01));
  reg [4:0] r0;
  initial r0 = 31;
  always @(negedge clk) if (a) r0 <= r0;
  reg [15:0] r1;
  initial r1 = 36635;
  always @(posedge clk) r1 <= ~(d + z01);
  reg [15:0] r2 = 12779;
  always @(negedge rj, posedge clk) begin if (a) r2 <= ({d, z00} + (a >> 1)); if (!rj) r2 <= 16'd49690; end
  reg [7:0] r3;
  always @(posedge ri, posedge clk) if (ri) r3 <= 8'd86; else r3 <= c;
  reg [4:0] r4 = 26;
  always @(posedge clk) if (rk) r4 <= 5'd15; else r4 <= r1;
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
endmodule
