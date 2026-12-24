module ck203_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck203_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 213; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck203(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [4:0] y_r1, output [4:0] y_r2, output [0:0] y_r3, output [7:0] y_r4, output [15:0] y_r5, output [0:0] y_r6, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck203_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x((~(a) < (e ^ 0))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck203_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x(c), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck203_c1 u10 (.ck(clk), .r(rst), .en(a), .x(((z01 + c) ? (a - z01) : (o01 | c))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck203_c1 #(3) u11 (.ck(ck2), .r(rst), .en(a), .x(4'd7), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(negedge rj or negedge clk) if (~rj) r0 <= 4'd15; else case (c[1:0]) 0: r0 <= ((z00 >> 1) < (z10 == b)); 1: r0 <= ((o11 | e) >> 1); 3: r0 <= ~r0; endcase
  reg [4:0] r1;
  always @(posedge clk, negedge rj) if (~rj) r1 <= 5'd19; else case ({a, b}) 0: r1 <= ((e >> 1) ^ (d ^ z00)); 1: r1 <= (z01 == 2); 3: r1 <= ~r1; endcase
  reg [4:0] r2 = 7;
  always @(posedge clk, posedge ri) if (ri == 1) r2 <= 5'd19; else case ({a, b}) 0: r2 <= (r0 | (a | z00)); 1: r2 <= ((0 & r0) >> 1); 3: r2 <= ~r2; endcase
  reg [0:0] r3 = 1;
  always @(posedge rst, posedge ck2) if (rst & 1'b1) r3 <= 1'd0; else case (c[1:0]) 0: r3 <= ((z11 & r1) ? {o00, a} : z01); 1: r3 <= (r1 >> 1); 3: r3 <= ~r3; endcase
  reg [7:0] r4 = 148;
  always @(posedge clk or posedge ri) if (ri) r4 <= 8'd69; else if (b) r4 <= d;
  reg [15:0] r5 = 25958;
  always @(negedge clk) r5 <= ((d ? r4 : r2) & (o11 < r2));
  reg [0:0] r6 = 0;
  always @(posedge clk) if (!rst_n) r6 <= 1'd1; else begin if (a) r6 <= ({o00, z00} >> 1); else if (b) r6 <= r6 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ((r4 == b) == {r6, c}); always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_r6 = r6;
  assign y_mq = mq;
endmodule
