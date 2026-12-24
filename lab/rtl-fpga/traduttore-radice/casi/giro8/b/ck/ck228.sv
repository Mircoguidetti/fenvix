module ck228_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 133;
  always @(negedge ck or posedge r) if (r) o <= 180; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck228_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 2;
  always @(posedge ck or negedge r) if (!r) o <= 3; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck228(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [4:0] y_r0, output [3:0] y_r1, output [7:0] y_r2, output [3:0] y_r3, output [3:0] y_r4, output [0:0] y_r5, output [15:0] y_r6, output [7:0] y_mq);
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck228_c0 u00 (.ck(clk), .r(rst), .en(1'b1), .x(a), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck228_c0 #(3) u01 (.ck(clk), .r(rst), .en(a), .x({a, d}), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck228_c1 u10 (.ck(clk), .r(rst_n), .en(1'b1), .x({o00, d}), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck228_c1 u11 (.ck(clk), .r(rst), .en(b), .x(((z10 | z10) < o10)), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge ck2) if (b) r0 <= o01;
  reg [3:0] r1;
  always @(negedge rst_n, posedge clk) if (!rst_n) r1 <= 4'd15; else case ({a, b}) 0: r1 <= ((c | z01) + (a ? a : z00)); 1: r1 <= e; 3: r1 <= ~r1; endcase
  reg [7:0] r2;
  always @(negedge clk or posedge rst) if (rst == 1'b1) r2 <= 8'd118; else case (c[1:0]) 0: r2 <= (o01 < (o11 ^ e)); 1: r2 <= ~((z11 == d)); 3: r2 <= ~r2; endcase
  reg [3:0] r3;
  always @(negedge clk, posedge rst) if (rst) r3 <= 4'd6; else if (a) r3 <= (r0 == ~(o11));
  reg [3:0] r4 = 8;
  always @(posedge clk) r4[1:0] <= z01;
  always @(posedge clk) r4[3:2] <= a;
  reg [0:0] r5;
  always @(negedge rj or posedge ck2) if (!rj) r5 <= 1'd1; else r5 <= z11;
  reg [15:0] r6;
  always @(posedge clk) if (!rst_n) r6 <= 16'd20479; else if (b) r6 <= ((r4 ^ 4'd14) | o01);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ~((a >> 1)); always @(negedge ck2) mq <= m[c[3:2]];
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
