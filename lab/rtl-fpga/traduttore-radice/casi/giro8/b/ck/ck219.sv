module ck219_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or posedge r) if (r) o <= 4; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck219(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [15:0] y_r0, output [4:0] y_r1, output [0:0] y_r2, output [4:0] y_r3, output [3:0] y_r4);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck219_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(1'b1), .x(c), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck219_c0 u01 (.ck(clk), .r(rst_n), .en(a), .x(1'd1), .o(o01), .z(z01));
  reg [15:0] r0;
  always @(negedge clk or posedge rk) if (rk) r0 <= 16'd2290; else r0 <= b;
  reg [4:0] r1 = 0;
  always @(negedge rst_n or posedge ck2) if (!rst_n || 1'b0) r1 <= 5'd21; else begin if (a) r1 <= ((c < z01) + (z00 - e)); else if (b) r1 <= r1 + 1; end
  reg [0:0] r2;
  always @(negedge clk or negedge rst_n) if (!rst_n || 1'b0) r2 <= 1'd1; else r2 <= ~(~(o01));
  reg [4:0] r3;
  always @(posedge clk) r3 <= ((o00 + r2) - (6 ? a : r1));
  reg [3:0] r4;
  always @(posedge clk) begin if (a) r4 <= ~(1'd1); else if (b) r4 <= r4 + 1; end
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
