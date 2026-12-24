module ck239_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 25;
  always @(negedge ck or negedge r) if (!r) o <= 166; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck239_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck or posedge r) if (r) o <= 15; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck239(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [3:0] y_r1, output [0:0] y_r2, output [7:0] y_r3, output [15:0] y_r4, output [7:0] y_mq);
  wire [7:0] o00, z00; ck239_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x((4'd11 == (e + e))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck239_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(1'b1), .x(((a ? d : 4'd10) | (d & z00))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck239_c1 u10 (.ck(ck2), .r(rst), .en(a), .x(((5 ^ a) >> 1)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck239_c1 u11 (.ck(ck2), .r(rst_n), .en(a), .x((z10 < z01)), .o(o11), .z(z11));
  reg [0:0] r0 = 1;
  always @(negedge clk) r0 <= ~((z01 | 4));
  reg [3:0] r1;
  always @(negedge rst_n, posedge clk) if (rst_n == 0) r1 <= 4'd3; else if (a) r1 <= z11;
  reg [0:0] r2 = 0;
  always @(negedge ck2) case ({a, b}) 0: r2 <= (c >> 1); 1: r2 <= ((0 - d) ^ z11); 3: r2 <= ~r2; endcase
  reg [7:0] r3;
  always @(posedge clk or posedge rst) if (rst & 1'b1) r3 <= 8'd64; else if (a) r3 <= ((c ^ o01) - (r3 ? r1 : o10));
  reg [15:0] r4;
  always @(posedge clk) if (rst_n == 0) r4 <= 16'd29928; else r4 <= a;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= o01; always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
