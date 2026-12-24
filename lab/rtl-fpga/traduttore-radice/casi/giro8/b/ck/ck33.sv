module ck33_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 157;
  always @(negedge ck or posedge r) if (r) o <= 81; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck33(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [3:0] y_r0, output [4:0] y_r1, output [7:0] y_r2, output [4:0] y_r3, output [3:0] y_r4);
  wire [7:0] o00, z00; ck33_c0 #(3) u00 (.ck(ck2), .r(rst), .en(1'b1), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck33_c0 u01 (.ck(clk), .r(rst), .en(a), .x((c + 8)), .o(o01), .z(z01));
  reg [3:0] r0;
  always @(posedge clk) begin if (b) r0[0:0] <= ((e < d) - z00); if (a) r0[3:1] <= ((b & b) | (o00 >> 1)); end
  reg [4:0] r1;
  always @(negedge rst_n or negedge clk) if (rst_n == 0) r1 <= 5'd17; else case (c[1:0]) 0: r1 <= ((z00 == z01) == d); 1: r1 <= ~(6 + 2); 3: r1 <= ~r1; endcase
  reg [7:0] r2 = 25;
  always @(posedge clk, negedge rst_n) if (rst_n == 1'b0) r2 <= 8'd45; else if (b) r2 <= (z00 ^ b);
  reg [4:0] r3;
  initial r3 = 4;
  always @(negedge ck2) if (a) r3[2:0] <= ((e & z01) | (b + a));
  always @(posedge ck2) if (a) r3[4:3] <= r2;
  reg [3:0] r4;
  initial r4 = 14;
  always @(posedge ck2 or posedge rst) if (rst != 0) r4 <= 4'd1; else case ({a, b}) 0: r4 <= ((1'd1 < d) ^ a); 1: r4 <= {o00, a}; 3: r4 <= ~r4; endcase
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
