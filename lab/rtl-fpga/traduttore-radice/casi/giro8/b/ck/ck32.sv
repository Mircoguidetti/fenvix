module ck32_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck or posedge r) if (r) o <= 139; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck32_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 0; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck32(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [0:0] y_r1, output [7:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck32_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(((8'd90 + 6) & (8'd1 & 9))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck32_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x(((8'd12 + d) ? (4'd7 ? e : b) : z00)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck32_c1 #(3) u10 (.ck(ck2), .r(rst_n), .en(1'b1), .x({z01, e}), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck32_c1 #(3) u11 (.ck(clk), .r(rst_n), .en(a), .x((o01 ? (d >> 1) : (1'd1 < o10))), .o(o11), .z(z11));
  reg [0:0] r0 = 0;
  always @(negedge rj or negedge ck2) begin case ({a, b}) 0: r0 <= (z11 - (z00 + z00)); 1: r0 <= (a | (o01 - z10)); 3: r0 <= ~r0; endcase if (~rj) r0 <= 1'd1; end
  reg [0:0] r1 = 0;
  always @(posedge rk, negedge ck2) if (rk) r1 <= 1'd0; else if (b) r1 <= (z01 ? z00 : c);
  reg [7:0] r2 = 7;
  always @(negedge rj, posedge ck2) if (~rj) r2 <= 8'd199; else case ({a, b}) 0: r2 <= ((c >> 1) - z10); 1: r2 <= a; 3: r2 <= ~r2; endcase
  reg [7:0] r3;
  always @(posedge clk) begin r3[6:0] <= ((z11 ^ a) == (z01 ? r1 : z00)); if (b) r3[7:7] <= o00; end
  reg [3:0] r4 = 9;
  always @(negedge ck2) begin if (b) r4[2:0] <= ((z10 == 8'd52) + ~o01); if (a) r4[3:3] <= ((z11 - o00) >> 1); end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (r3 + ~1'd0); always @(posedge clk) mq <= m[c[3:2]];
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
