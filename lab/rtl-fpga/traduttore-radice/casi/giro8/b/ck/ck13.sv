module ck13_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 69; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck13(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_r0, output [4:0] y_r1, output [0:0] y_r2, output [15:0] y_r3, output [3:0] y_r4, output [15:0] y_r5, output [0:0] y_r6);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck13_c0 u00 (.ck(ck2), .r(rst), .en(b), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck13_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(1), .o(o01), .z(z01));
  reg [7:0] r0;
  initial r0 = 93;
  always @(negedge clk) if (a) r0 <= (~4 == (b ^ b));
  reg [4:0] r1;
  initial r1 = 1;
  always @(posedge ck2) case (c[1:0]) 0: r1 <= r0; 1: r1 <= z00; 3: r1 <= ~r1; endcase
  reg [0:0] r2;
  initial r2 = 1;
  always @(negedge clk) if (~rj) r2 <= 1'd1; else if (b) r2 <= ((1 ? o01 : o01) ? r2 : 7);
  reg [15:0] r3 = 6722;
  always @(posedge clk) r3 <= r0;
  reg [3:0] r4;
  always @(posedge clk) begin if (a) r4[0:0] <= ((6 & d) - (r3 + 8'd113)); r4[3:1] <= b; end
  reg [15:0] r5;
  initial r5 = 30863;
  always @(posedge clk) begin if (a) r5[12:0] <= ((e + o01) + (o00 ^ 9)); if (a) r5[15:13] <= {z00, o00}; end
  reg [0:0] r6 = 0;
  always @(negedge rj or posedge clk) if (~rj) r6 <= 1'd0; else if (b) r6 <= (b + a);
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
