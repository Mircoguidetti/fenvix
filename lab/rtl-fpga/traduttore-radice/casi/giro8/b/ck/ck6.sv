module ck6_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 6; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck6_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 165;
  always @(posedge ck or negedge r) if (!r) o <= 30; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck6(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [4:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~(rst_n);
  wire [2:0] o00, z00; ck6_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x((a < b)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck6_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x((c & c)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck6_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(1'b1), .x(d), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck6_c1 #(3) u11 (.ck(ck2), .r(rst_n), .en(b), .x({e, e}), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(posedge clk) r0[0:0] <= o10;
  always @(posedge clk) if (b) r0[3:1] <= ~(6 - o01);
  reg [0:0] r1;
  initial r1 = 0;
  always @(posedge clk or negedge rst_n) if (rst_n == 0) r1 <= 1'd1; else begin if (a) r1 <= b; else if (b) r1 <= r1 + 1; end
  reg [0:0] r2;
  always @(negedge ck2) if (b) r2 <= {a, r2};
  reg [4:0] r3;
  always @(negedge rst_n or posedge clk) if (rst_n == 0) r3 <= 5'd20; else case (c[1:0]) 0: r3 <= ((z11 < e) < {o00, o11}); 1: r3 <= c; 3: r3 <= ~r3; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ~(c | o11); always @(posedge clk) mq <= m[c[3:2]];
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
