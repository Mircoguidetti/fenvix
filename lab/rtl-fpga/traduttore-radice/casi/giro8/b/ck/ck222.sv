module ck222_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 251; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck222_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 4; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck222(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [7:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [15:0] y_r3, output [15:0] y_r4, output [0:0] y_r5, output [0:0] y_r6);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [7:0] o00, z00; ck222_c0 u00 (.ck(ck2), .r(rst), .en(a), .x(7), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck222_c0 #(3) u01 (.ck(ck2), .r(rst), .en(b), .x((b < {e, a})), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck222_c1 #(3) u10 (.ck(clk), .r(rst), .en(a), .x(c), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck222_c1 #(3) u11 (.ck(clk), .r(rst), .en(1'b1), .x(o00), .o(o11), .z(z11));
  reg [7:0] r0;
  always @(posedge clk) begin if (a) r0 <= e; else if (b) r0 <= r0 + 1; end
  reg [0:0] r1;
  always @(posedge ri or negedge clk) if (ri == 1) r1 <= 1'd1; else r1 <= ((1'd1 ^ z01) < (z11 ? e : d));
  reg [0:0] r2;
  always @(posedge clk) if (rst != 0) r2 <= 1'd1; else begin if (a) r2 <= a; else if (b) r2 <= r2 + 1; end
  reg [15:0] r3;
  always @(negedge clk) begin if (a) r3 <= 0; else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  always @(posedge ri or posedge clk) if (ri == 1) r4 <= 16'd11609; else if (b) r4 <= (d + (r0 == c));
  reg [0:0] r5;
  always @(posedge ri or posedge ck2) if (ri) r5 <= 1'd0; else begin if (a) r5 <= 4'd4; else if (b) r5 <= r5 + 1; end
  reg [0:0] r6 = 0;
  always @(negedge clk or posedge ri) if (ri == 1) r6 <= 1'd1; else if (b) r6 <= a;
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
  assign y_r6 = r6;
endmodule
