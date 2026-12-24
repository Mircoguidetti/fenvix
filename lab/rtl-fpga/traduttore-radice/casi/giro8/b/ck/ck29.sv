module ck29_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or posedge r) if (r) o <= 1; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck29_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck29(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [7:0] y_r3, output [7:0] y_mq);
  wire [2:0] o00, z00; ck29_c0 #(3) u00 (.ck(ck2), .r(rst), .en(b), .x((c < (1'd1 + e))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck29_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(({c, e} ? (d >> 1) : (5 < b))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck29_c1 u10 (.ck(ck2), .r(rst), .en(a), .x(z01), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck29_c1 #(3) u11 (.ck(ck2), .r(rst), .en(1'b1), .x(b), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge ck2, posedge rst) begin r0 <= (8 ^ (z11 < a)); if (rst != 0) r0 <= 5'd10; end
  reg [4:0] r1;
  initial r1 = 21;
  always @(posedge rst, posedge clk) begin case (c[1:0]) 0: r1 <= ((o00 - a) < e); 1: r1 <= (z00 - (e - o01)); 3: r1 <= ~r1; endcase if (rst != 0) r1 <= 5'd5; end
  reg [3:0] r2;
  always @(negedge rst_n or posedge clk) if (~rst_n) r2 <= 4'd15; else begin if (a) r2 <= r0; else if (b) r2 <= r2 + 1; end
  reg [7:0] r3;
  always @(posedge clk) r3[4:0] <= b;
  always @(posedge ck2) r3[7:5] <= z01;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ((o10 < o00) ^ (a ? c : z00)); always @(negedge clk) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
