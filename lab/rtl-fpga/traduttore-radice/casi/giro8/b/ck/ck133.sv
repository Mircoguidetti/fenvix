module ck133_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck133(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [3:0] y_r0, output [3:0] y_r1, output [7:0] y_r2, output [0:0] y_r3, output [3:0] y_r4, output [3:0] y_r5, output [0:0] y_r6);
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck133_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x(((8'd239 - c) == (e == 8'd62))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck133_c0 u01 (.ck(ck2), .r(rst_n), .en(b), .x(((a == e) & 7)), .o(o01), .z(z01));
  reg [3:0] r0;
  always @(posedge clk) if (rst != 0) r0 <= 4'd11; else if (a) r0 <= ((o01 ? 8'd132 : z00) | (b - b));
  reg [3:0] r1;
  always @(posedge ck2) r1 <= (~z00 == o00);
  reg [7:0] r2 = 125;
  always @(posedge clk) case ({a, b}) 0: r2 <= {e, r0}; 1: r2 <= ({z00, a} ? {z01, e} : (r0 - r1)); 3: r2 <= ~r2; endcase
  reg [0:0] r3;
  always @(posedge rst or negedge clk) if (rst == 1'b1) r3 <= 1'd1; else r3 <= d;
  reg [3:0] r4 = 3;
  always @(negedge ck2) if (a) r4 <= (1'd1 < (r3 + d));
  reg [3:0] r5;
  always @(negedge rst_n or posedge clk) if (rst_n == 1'b0) r5 <= 4'd6; else if (a) r5 <= ((d | d) ? (b == r4) : (r1 < a));
  reg [0:0] r6;
  initial r6 = 0;
  always @(posedge clk, posedge rst) if (rst & 1'b1) r6 <= 1'd1; else case ({a, b}) 0: r6 <= z00; 1: r6 <= ({d, r1} | (r5 >> 1)); 3: r6 <= ~r6; endcase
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
