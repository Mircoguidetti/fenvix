module ck12_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 2;
  always @(posedge ck or posedge r) if (r) o <= 3; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck12(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [0:0] y_r0, output [7:0] y_r1, output [15:0] y_r2, output [3:0] y_r3, output [0:0] y_r4);
  wire rk = rst;
  wire [2:0] o00, z00; ck12_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(a), .x((~4 ^ (c - a))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck12_c0 #(3) u01 (.ck(ck2), .r(rst), .en(b), .x((e == (b ^ o00))), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(posedge rst, negedge clk) begin begin if (a) r0 <= o00; else if (b) r0 <= r0 + 1; end if (rst === 1'b1) r0 <= 1'd1; end
  reg [7:0] r1 = 31;
  always @(posedge clk) r1[0:0] <= o01;
  always @(negedge clk) if (b) r1[7:1] <= ((c ^ z00) & (b - b));
  reg [15:0] r2;
  initial r2 = 13264;
  always @(negedge ck2) if (rk) r2 <= 16'd5608; else case ({a, b}) 0: r2 <= (r1 >> 1); 1: r2 <= ((r0 == z00) == (6 == b)); 3: r2 <= ~r2; endcase
  reg [3:0] r3;
  always @(posedge rk or negedge clk) begin r3 <= ((1'd0 >> 1) - d); if (rk) r3 <= 4'd15; end
  reg [0:0] r4 = 1;
  always @(negedge ck2) r4 <= (r4 - ~b);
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
