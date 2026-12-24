module ck16_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck16(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_r0, output [15:0] y_r1, output [15:0] y_r2, output [7:0] y_r3, output [15:0] y_r4);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck16_c0 u00 (.ck(ck2), .r(rst_n), .en(b), .x((e ^ {a, a})), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck16_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x({d, z00}), .o(o01), .z(z01));
  reg [7:0] r0 = 103;
  always @(posedge ri or posedge ck2) if (ri == 1) r0 <= 8'd122; else r0 <= ((b ^ o00) + (a == b));
  reg [15:0] r1;
  always @(negedge clk) if (rst) r1 <= 16'd16784; else begin if (a) r1 <= c; else if (b) r1 <= r1 + 1; end
  reg [15:0] r2;
  initial r2 = 8180;
  always @(posedge clk) begin if (b) r2[4:0] <= ({o01, e} & r1); if (b) r2[15:5] <= z00; end
  reg [7:0] r3;
  always @(posedge ck2) if (ri) r3 <= 8'd21; else begin if (a) r3 <= z01; else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  initial r4 = 49663;
  always @(negedge rj or posedge clk) if (~rj) r4 <= 16'd54810; else begin if (a) r4 <= a; else if (b) r4 <= r4 + 1; end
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
