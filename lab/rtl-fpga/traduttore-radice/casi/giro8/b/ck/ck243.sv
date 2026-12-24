module ck243_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 199; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck243(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [15:0] y_r0, output [7:0] y_r1, output [0:0] y_r2, output [7:0] y_r3, output [4:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck243_c0 u00 (.ck(ck2), .r(rst_n), .en(1'b1), .x({c, d}), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck243_c0 #(3) u01 (.ck(ck2), .r(rst), .en(b), .x(4), .o(o01), .z(z01));
  reg [15:0] r0;
  always @(negedge rj or posedge clk) if (!rj) r0 <= 16'd56631; else if (a) r0 <= d;
  reg [7:0] r1;
  always @(negedge clk) r1 <= (r0 ^ b);
  reg [0:0] r2 = 0;
  always @(negedge ck2) if (~rj) r2 <= 1'd0; else begin if (a) r2 <= ((z00 ^ r1) ^ (o00 | r0)); else if (b) r2 <= r2 + 1; end
  reg [7:0] r3;
  always @(posedge clk) case (c[1:0]) 0: r3 <= 8'd195; 1: r3 <= (~(d) == (z00 < z01)); 3: r3 <= ~r3; endcase
  reg [4:0] r4;
  always @(posedge clk, posedge rst) if (rst & 1'b1) r4 <= 5'd29; else begin if (a) r4 <= ~(c); else if (b) r4 <= r4 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= o01; always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
