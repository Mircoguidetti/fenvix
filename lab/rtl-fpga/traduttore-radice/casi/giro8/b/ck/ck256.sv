module ck256_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck256(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [3:0] y_r3, output [3:0] y_r4, output [3:0] y_r5, output [4:0] y_r6);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck256_c0 u00 (.ck(ck2), .r(rst), .en(a), .x(d), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck256_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(a), .x(((2 >> 1) ^ (e < d))), .o(o01), .z(z01));
  reg [0:0] r0 = 0;
  always @(posedge clk) if (b) r0 <= a;
  reg [4:0] r1;
  initial r1 = 17;
  always @(negedge clk) if (a) r1 <= 8;
  reg [3:0] r2 = 4;
  always @(posedge clk, posedge rst) if (rst) r2 <= 4'd14; else r2 <= (~(a) < (b & e));
  reg [3:0] r3;
  always @(posedge clk) begin if (a) r3 <= z01; else if (b) r3 <= r3 + 1; end
  reg [3:0] r4;
  always @(negedge clk) begin if (a) r4 <= z01; else if (b) r4 <= r4 + 1; end
  reg [3:0] r5 = 8;
  always @(posedge clk) if (rk) r5 <= 4'd2; else case (c[1:0]) 0: r5 <= ((z00 < o00) ^ r0); 1: r5 <= r4; 3: r5 <= ~r5; endcase
  reg [4:0] r6 = 31;
  always @(negedge rj or posedge ck2) if (~rj) r6 <= 5'd18; else begin if (a) r6 <= (~(r2) >> 1); else if (b) r6 <= r6 + 1; end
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
  assign y_r6 = r6;
endmodule
