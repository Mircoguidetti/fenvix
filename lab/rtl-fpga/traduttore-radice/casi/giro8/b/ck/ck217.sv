module ck217_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 86; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck217_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(posedge ck or posedge r) if (r) o <= 7; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck217(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [0:0] y_r3, output [0:0] y_r4, output [0:0] y_r5, output [7:0] y_mq);
  wire ri = !rst_n;
  wire [7:0] o00, z00; ck217_c0 u00 (.ck(ck2), .r(rst), .en(b), .x((b ^ (c | d))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck217_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(a), .x(((a < a) ^ (d | e))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck217_c1 #(3) u10 (.ck(ck2), .r(rst_n), .en(a), .x(c), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck217_c1 u11 (.ck(ck2), .r(rst_n), .en(1'b1), .x((o01 < (4 ? o10 : 8))), .o(o11), .z(z11));
  reg [0:0] r0 = 0;
  always @(negedge rst_n or negedge clk) if (!rst_n) r0 <= 1'd1; else begin if (a) r0 <= z00; else if (b) r0 <= r0 + 1; end
  reg [4:0] r1;
  always @(negedge clk or negedge rst_n) if (rst_n == 1'b0) r1 <= 5'd16; else begin if (a) r1 <= ((e - z01) | (a | o11)); else if (b) r1 <= r1 + 1; end
  reg [3:0] r2;
  always @(negedge ck2) if (!rst_n || 1'b0) r2 <= 4'd10; else begin if (a) r2 <= o00; else if (b) r2 <= r2 + 1; end
  reg [0:0] r3;
  always @(posedge ri, posedge ck2) if (ri) r3 <= 1'd0; else if (b) r3 <= z00;
  reg [0:0] r4;
  always @(posedge clk or posedge ri) if (ri) r4 <= 1'd0; else r4 <= ({z11, z10} == (o00 - o01));
  reg [0:0] r5;
  always @(posedge ck2) if (a) r5 <= {b, z00};
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= (r5 ^ 7); always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
