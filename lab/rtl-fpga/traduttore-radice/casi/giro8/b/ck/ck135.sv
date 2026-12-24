module ck135_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 109;
  always @(posedge ck or negedge r) if (!r) o <= 183; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck135_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 161;
  always @(posedge ck or negedge r) if (!r) o <= 91; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck135(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [15:0] y_r0, output [0:0] y_r1, output [3:0] y_r2, output [15:0] y_r3, output [4:0] y_r4, output [15:0] y_r5, output [0:0] y_r6, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [7:0] o00, z00; ck135_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck135_c0 u01 (.ck(clk), .r(rst_n), .en(b), .x((e + (o00 & 8))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck135_c1 #(3) u10 (.ck(clk), .r(rst), .en(1'b1), .x((z00 & (1'd0 >> 1))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck135_c1 u11 (.ck(ck2), .r(rst), .en(1'b1), .x(((d + 2) ^ (o01 | o00))), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(posedge clk) if (!rst_n) r0 <= 16'd62632; else if (a) r0 <= o10;
  reg [0:0] r1 = 1;
  always @(posedge clk) if (ri == 1) r1 <= 1'd1; else case ({a, b}) 0: r1 <= z11; 1: r1 <= {c, o00}; 3: r1 <= ~r1; endcase
  reg [3:0] r2 = 14;
  always @(posedge clk) if (ri == 1) r2 <= 4'd2; else begin if (a) r2 <= c; else if (b) r2 <= r2 + 1; end
  reg [15:0] r3;
  always @(posedge ri, posedge clk) if (ri) r3 <= 16'd10122; else r3 <= {b, b};
  reg [4:0] r4;
  always @(posedge clk) if (rst_n == 1'b0) r4 <= 5'd24; else case ({a, b}) 0: r4 <= z00; 1: r4 <= r3; 3: r4 <= ~r4; endcase
  reg [15:0] r5;
  always @(negedge rst_n or posedge ck2) if (rst_n == 1'b0) r5 <= 16'd10392; else begin if (a) r5 <= {a, r2}; else if (b) r5 <= r5 + 1; end
  reg [0:0] r6 = 0;
  always @(posedge clk) if (rst & 1'b1) r6 <= 1'd0; else begin if (a) r6 <= ((r3 ^ o00) >> 1); else if (b) r6 <= r6 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ({r5, b} >> 1); always @(posedge clk) mq <= m[c[3:2]];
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
  assign y_r6 = r6;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
