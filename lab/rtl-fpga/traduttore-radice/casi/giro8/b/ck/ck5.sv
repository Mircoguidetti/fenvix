module ck5_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 1; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck5_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck5(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [3:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck5_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x(((e & e) + (b ? d : b))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck5_c0 u01 (.ck(ck2), .r(rst_n), .en(a), .x((o00 ? 4'd1 : (b + o00))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck5_c1 u10 (.ck(clk), .r(rst), .en(1'b1), .x(8), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck5_c1 u11 (.ck(ck2), .r(rst_n), .en(1'b1), .x((o00 - o01)), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge ck2 or negedge rj) if (~rj) r0 <= 5'd5; else r0 <= ~o00;
  reg [4:0] r1;
  always @(negedge rj, posedge clk) if (~rj) r1 <= 5'd14; else case ({a, b}) 0: r1 <= (~8 & (z00 + e)); 1: r1 <= ((c | e) ? (z11 - o11) : (c & c)); 3: r1 <= ~r1; endcase
  reg [3:0] r2 = 7;
  always @(negedge clk) begin if (a) r2 <= (z01 | o00); else if (b) r2 <= r2 + 1; end
  reg [3:0] r3 = 6;
  always @(posedge ck2) if (!rj) r3 <= 4'd8; else if (b) r3 <= ((z11 < e) >> 1);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ({r1, z11} < {z11, r1}); always @(posedge ck2) mq <= m[c[3:2]];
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
