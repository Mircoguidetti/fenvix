module ck253_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 2;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck253_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 0;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck253(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [3:0] y_r1, output [7:0] y_r2, output [7:0] y_r3, output [0:0] y_r4, output [7:0] y_mq);
  wire [2:0] o00, z00; ck253_c0 #(3) u00 (.ck(ck2), .r(rst), .en(a), .x(d), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck253_c0 u01 (.ck(ck2), .r(rst_n), .en(a), .x(4), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck253_c1 u10 (.ck(ck2), .r(rst), .en(b), .x((~(a) ? (9 >> 1) : ~(a))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck253_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x(((z10 - b) | (z00 | z01))), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(posedge clk) if (!rst_n) r0 <= 1'd1; else if (a) r0 <= e;
  reg [3:0] r1;
  always @(posedge rst, posedge clk) if (rst == 1'b1) r1 <= 4'd14; else if (b) r1 <= ((b < r1) ^ o10);
  reg [7:0] r2;
  always @(posedge clk or posedge rst) if (rst) r2 <= 8'd34; else begin if (a) r2 <= ((c & o00) ^ (r1 & z10)); else if (b) r2 <= r2 + 1; end
  reg [7:0] r3 = 168;
  always @(negedge ck2) case ({a, b}) 0: r3 <= ({z00, b} == (z00 ? 1 : c)); 1: r3 <= (o11 < (z01 ? z01 : r0)); 3: r3 <= ~r3; endcase
  reg [0:0] r4 = 0;
  always @(posedge clk or posedge rst) if (rst) r4 <= 1'd0; else r4 <= r1;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ((r3 >> 1) ^ (r3 == z01)); always @(posedge ck2) mq <= m[c[3:2]];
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
