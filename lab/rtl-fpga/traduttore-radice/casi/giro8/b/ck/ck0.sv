module ck0_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck0(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [15:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [15:0] y_r3);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [7:0] o00, z00; ck0_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x(b), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck0_c0 u01 (.ck(clk), .r(rst), .en(a), .x(((e == 0) + ~e)), .o(o01), .z(z01));
  reg [15:0] r0;
  always @(negedge clk) r0[6:0] <= ((8'd54 ? o01 : 1) | 8'd231);
  always @(negedge ck2) if (a) r0[15:7] <= (4'd9 >> 1);
  reg [0:0] r1;
  always @(negedge ck2) begin if (a) r1 <= e; else if (b) r1 <= r1 + 1; end
  reg [0:0] r2 = 1;
  always @(posedge clk) if (a) r2 <= ((r0 | 8) ^ (o01 < 4'd0));
  reg [15:0] r3;
  always @(posedge rst, posedge clk) if (rst == 1'b1) r3 <= 16'd44885; else begin if (a) r3 <= ((r0 >> 1) < (c < r0)); else if (b) r3 <= r3 + 1; end
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
endmodule
