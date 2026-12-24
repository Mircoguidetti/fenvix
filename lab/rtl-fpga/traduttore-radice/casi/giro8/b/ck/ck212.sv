module ck212_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 3; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck212(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [4:0] y_r3);
  wire [2:0] o00, z00; ck212_c0 #(3) u00 (.ck(ck2), .r(rst), .en(a), .x(c), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck212_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(b), .x(d), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(negedge rst_n or posedge ck2) if (!rst_n || 1'b0) r0 <= 8'd61; else r0 <= ((3 + c) ? ~(b) : (a & 8'd180));
  reg [3:0] r1;
  always @(posedge clk) if (rst != 0) r1 <= 4'd5; else begin if (a) r1 <= r0; else if (b) r1 <= r1 + 1; end
  reg [4:0] r2 = 31;
  always @(negedge clk, negedge rst_n) if (~rst_n) r2 <= 5'd17; else r2 <= ((d < r2) ? (c < c) : (a < z00));
  reg [4:0] r3 = 5;
  always @(negedge clk, negedge rst_n) if (rst_n == 1'b0) r3 <= 5'd8; else case (c[1:0]) 0: r3 <= ((d ? a : 8'd95) ^ b); 1: r3 <= ((r2 + r0) & z00); 3: r3 <= ~r3; endcase
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
endmodule
