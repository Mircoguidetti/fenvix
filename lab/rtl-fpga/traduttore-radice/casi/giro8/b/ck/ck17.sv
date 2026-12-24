module ck17_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 162;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck17_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 85;
  always @(posedge ck or posedge r) if (r) o <= 164; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck17(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [4:0] y_r3);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [7:0] o00, z00; ck17_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(b), .x(b), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck17_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x((~8'd238 == z00)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck17_c1 #(3) u10 (.ck(ck2), .r(rst_n), .en(a), .x(((z01 < 1) ? (c - d) : e)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck17_c1 #(3) u11 (.ck(ck2), .r(rst), .en(b), .x(o10), .o(o11), .z(z11));
  reg [0:0] r0 = 0;
  always @(posedge rst or negedge clk) if (rst === 1'b1) r0 <= 1'd0; else case (c[1:0]) 0: r0 <= ((7 & z01) ^ (d >> 1)); 1: r0 <= ((o11 ^ c) - (z10 ? o11 : z00)); 3: r0 <= ~r0; endcase
  reg [3:0] r1;
  always @(negedge clk) if (ri == 1) r1 <= 4'd5; else begin if (a) r1 <= a; else if (b) r1 <= r1 + 1; end
  reg [4:0] r2;
  always @(posedge ck2 or posedge ri) if (ri == 1) r2 <= 5'd17; else r2 <= ((4 ^ z10) < {r1, o00});
  reg [4:0] r3 = 19;
  always @(negedge clk) if (b) r3[2:0] <= z11;
  always @(posedge ck2) r3[4:3] <= (r1 < (a < z01));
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
