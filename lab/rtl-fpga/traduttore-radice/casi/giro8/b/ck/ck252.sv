module ck252_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or posedge r) if (r) o <= 5; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck252(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [15:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = !rst_n;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck252_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x(b), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck252_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(1'b1), .x(6), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(negedge ck2) if (b) r0 <= (~(9) ? (a - z01) : (o00 ? a : o01));
  reg [3:0] r1 = 15;
  always @(posedge rst, negedge clk) begin r1 <= ((a & a) | 0); if (rst & 1'b1) r1 <= 4'd8; end
  reg [4:0] r2;
  initial r2 = 1;
  always @(negedge clk or posedge rk) if (rk) r2 <= 5'd9; else case (c[1:0]) 0: r2 <= o01; 1: r2 <= ((z01 ^ z00) + ~(o00)); 3: r2 <= ~r2; endcase
  reg [15:0] r3 = 50105;
  always @(posedge rst or posedge clk) if (rst != 0) r3 <= 16'd60686; else begin if (a) r3 <= ((o00 >> 1) ? c : (r2 == e)); else if (b) r3 <= r3 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (o00 < e); always @(negedge ck2) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
