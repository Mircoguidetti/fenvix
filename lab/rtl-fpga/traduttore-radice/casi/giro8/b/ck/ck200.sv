module ck200_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 3;
  always @(negedge ck or posedge r) if (r) o <= 5; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck200_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 124; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck200(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [7:0] y_r3, output [4:0] y_r4, output [15:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck200_c0 u00 (.ck(clk), .r(rst), .en(1'b1), .x(c), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck200_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x(((9 & 9) < 8'd105)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck200_c1 u10 (.ck(clk), .r(rst_n), .en(b), .x(((a < z00) & 1)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck200_c1 u11 (.ck(ck2), .r(rst), .en(1'b1), .x(~(~(e))), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(posedge clk) case (c[1:0]) 0: r0 <= ~((z01 - b)); 1: r0 <= ((o10 ? z00 : z11) ? (z01 ? c : o00) : (z11 & 1)); 3: r0 <= ~r0; endcase
  reg [3:0] r1 = 12;
  always @(posedge clk) case (c[1:0]) 0: r1 <= (d ? (o00 < o00) : a); 1: r1 <= o11; 3: r1 <= ~r1; endcase
  reg [4:0] r2 = 1;
  always @(posedge rk, posedge ck2) if (rk) r2 <= 5'd16; else r2 <= r1;
  reg [7:0] r3;
  always @(negedge clk) if (ri) r3 <= 8'd128; else begin if (a) r3 <= ((7 | o00) | r0); else if (b) r3 <= r3 + 1; end
  reg [4:0] r4;
  always @(posedge rst or posedge ck2) if (rst) r4 <= 5'd26; else case (c[1:0]) 0: r4 <= {r0, z01}; 1: r4 <= ((z10 | o01) ^ (z00 ^ r2)); 3: r4 <= ~r4; endcase
  reg [15:0] r5 = 21265;
  always @(negedge ck2 or posedge rk) begin r5 <= o11; if (rk) r5 <= 16'd26819; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= r5; always @(posedge ck2) mq <= m[c[3:2]];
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
  assign y_r4 = r4;
  assign y_r5 = r5;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
