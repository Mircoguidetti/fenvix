module ck249_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 80; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck249(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [3:0] y_r3, output [15:0] y_r4, output [4:0] y_r5, output [4:0] y_r6, output [7:0] y_mq, output [7:0] y_ma);
  wire rk = rst;
  wire [7:0] o00, z00; ck249_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(1'b1), .x(((b | a) ? (b - a) : ~(a))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck249_c0 #(3) u01 (.ck(clk), .r(rst), .en(a), .x(((b + a) | (a | a))), .o(o01), .z(z01));
  reg [7:0] r0 = 168;
  always @(posedge rst or posedge clk) if (rst & 1'b1) r0 <= 8'd94; else r0 <= ((z01 ^ 7) ? (o01 ? 1 : b) : (d + c));
  reg [0:0] r1;
  always @(negedge rst_n, posedge clk) if (~rst_n) r1 <= 1'd0; else if (a) r1 <= ((o00 ? a : z01) - o01);
  reg [0:0] r2;
  always @(negedge ck2) case (c[1:0]) 0: r2 <= ((r0 == z01) - r1); 1: r2 <= ~((a == z00)); 3: r2 <= ~r2; endcase
  reg [3:0] r3;
  always @(negedge ck2, posedge rk) if (rk) r3 <= 4'd10; else if (a) r3 <= d;
  reg [15:0] r4;
  always @(negedge rst_n, negedge clk) if (~rst_n) r4 <= 16'd38437; else begin if (a) r4 <= {r2, r1}; else if (b) r4 <= r4 + 1; end
  reg [4:0] r5 = 12;
  always @(negedge ck2, posedge rst) if (rst & 1'b1) r5 <= 5'd20; else r5 <= b;
  reg [4:0] r6;
  always @(negedge clk) begin if (a) r6 <= 1'd0; else if (b) r6 <= r6 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= r3; always @(negedge clk) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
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
