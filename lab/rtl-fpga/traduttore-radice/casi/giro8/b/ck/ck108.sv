module ck108_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 3; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck108_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 4;
  always @(negedge ck or negedge r) if (!r) o <= 4; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck108(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [4:0] y_r0, output [4:0] y_r1, output [4:0] y_r2, output [4:0] y_r3);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [2:0] o00, z00; ck108_c0 u00 (.ck(clk), .r(rst_n), .en(b), .x(~{c, d}), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck108_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x((e >> 1)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck108_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(1'b1), .x((~e - b)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck108_c1 u11 (.ck(ck2), .r(rst_n), .en(a), .x(~4'd10), .o(o11), .z(z11));
  reg [4:0] r0;
  initial r0 = 19;
  always @(posedge clk) if (b) r0[1:0] <= ({z11, b} ? z11 : ~d);
  always @(posedge clk) r0[4:2] <= ~(o11 & d);
  reg [4:0] r1;
  always @(negedge ck2) if (rst) r1 <= 5'd4; else begin if (a) r1 <= b; else if (b) r1 <= r1 + 1; end
  reg [4:0] r2 = 3;
  always @(posedge rst or posedge clk) if (rst & 1'b1) r2 <= 5'd15; else if (b) r2 <= a;
  reg [4:0] r3 = 26;
  always @(posedge clk or posedge rst) if (rst == 1'b1) r3 <= 5'd20; else case (c[1:0]) 0: r3 <= ((o00 + a) + (z10 == z11)); 1: r3 <= {o01, a}; 3: r3 <= ~r3; endcase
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
