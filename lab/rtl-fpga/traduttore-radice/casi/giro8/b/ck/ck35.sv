module ck35_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 7;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck35_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or posedge r) if (r) o <= 7; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck35(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [4:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [15:0] y_r3);
  wire [7:0] o00, z00; ck35_c0 #(3) u00 (.ck(ck2), .r(rst), .en(b), .x(a), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck35_c0 u01 (.ck(clk), .r(rst), .en(b), .x(~(z00 + e)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck35_c1 #(3) u10 (.ck(clk), .r(rst), .en(1'b1), .x((~a | (o01 & c))), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck35_c1 #(3) u11 (.ck(clk), .r(rst), .en(a), .x(((d >> 1) | o00)), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge rst, negedge ck2) if (rst == 1'b1) r0 <= 5'd25; else if (b) r0 <= 9;
  reg [0:0] r1 = 0;
  always @(negedge clk) case (c[1:0]) 0: r1 <= d; 1: r1 <= 8; 3: r1 <= ~r1; endcase
  reg [0:0] r2;
  always @(posedge clk or negedge rst_n) if (rst_n == 1'b0) r2 <= 1'd1; else begin if (a) r2 <= o00; else if (b) r2 <= r2 + 1; end
  reg [15:0] r3;
  always @(posedge rst or posedge clk) begin begin if (a) r3 <= a; else if (b) r3 <= r3 + 1; end if (rst === 1'b1) r3 <= 16'd4006; end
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
