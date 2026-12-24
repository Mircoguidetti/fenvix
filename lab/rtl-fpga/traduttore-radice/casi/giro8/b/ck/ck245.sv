module ck245_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 228; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck245_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 6; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck245(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [3:0] y_r0, output [7:0] y_r1, output [15:0] y_r2, output [7:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire [7:0] o00, z00; ck245_c0 #(3) u00 (.ck(ck2), .r(rst), .en(1'b1), .x((c + 8'd32)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck245_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x(a), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck245_c1 #(3) u10 (.ck(clk), .r(rst), .en(1'b1), .x(((o00 & z01) ^ ~(6))), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck245_c1 u11 (.ck(ck2), .r(rst_n), .en(1'b1), .x(a), .o(o11), .z(z11));
  reg [3:0] r0 = 14;
  always @(posedge clk) if (rst != 0) r0 <= 4'd11; else if (b) r0 <= (a >> 1);
  reg [7:0] r1;
  always @(negedge ck2 or negedge rst_n) if (rst_n == 0) r1 <= 8'd10; else case ({a, b}) 0: r1 <= (o00 ? (c < z11) : (8'd206 ^ o10)); 1: r1 <= ((o00 + r0) | (o11 < o11)); 3: r1 <= ~r1; endcase
  reg [15:0] r2 = 57796;
  always @(posedge clk or posedge rst) if (rst & 1'b1) r2 <= 16'd52505; else r2 <= ((z10 == b) >> 1);
  reg [7:0] r3;
  always @(negedge clk) begin if (a) r3 <= ({o10, r1} == o10); else if (b) r3 <= r3 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= e; always @(posedge ck2) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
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
  assign y_ma = ma;
endmodule
