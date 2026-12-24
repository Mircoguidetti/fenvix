module ck224_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 7; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck224_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 17;
  always @(posedge ck or posedge r) if (r) o <= 30; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck224(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [0:0] y_r1, output [7:0] y_r2, output [15:0] y_r3, output [7:0] y_r4, output [7:0] y_r5);
  wire ri = ~rst_n;
  wire rk = rst;
  wire [2:0] o00, z00; ck224_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x((7 == e)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck224_c0 u01 (.ck(ck2), .r(rst), .en(a), .x((a - 0)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck224_c1 #(3) u10 (.ck(ck2), .r(rst_n), .en(b), .x(z01), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck224_c1 #(3) u11 (.ck(clk), .r(rst), .en(1'b1), .x(((z01 >> 1) == (z01 | z10))), .o(o11), .z(z11));
  reg [0:0] r0 = 1;
  always @(posedge clk) if (ri) r0 <= 1'd1; else begin if (a) r0 <= ({z10, o11} ^ {o11, z00}); else if (b) r0 <= r0 + 1; end
  reg [0:0] r1 = 0;
  always @(negedge clk) begin if (a) r1 <= ((z10 | z11) ? (8 - c) : 2); else if (b) r1 <= r1 + 1; end
  reg [7:0] r2;
  always @(posedge clk) r2[2:0] <= r1;
  always @(posedge ck2) if (b) r2[7:3] <= b;
  reg [15:0] r3;
  always @(posedge clk) begin if (a) r3 <= o01; else if (b) r3 <= r3 + 1; end
  reg [7:0] r4;
  always @(posedge ck2 or posedge ri) if (ri) r4 <= 8'd116; else r4 <= c;
  reg [7:0] r5;
  always @(posedge clk or negedge rst_n) if (rst_n == 0) r5 <= 8'd23; else case ({a, b}) 0: r5 <= 5; 1: r5 <= ((o11 == o11) == {z00, z00}); 3: r5 <= ~r5; endcase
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
endmodule
