module ck111_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 160; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck111(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [4:0] y_r0, output [0:0] y_r1, output [3:0] y_r2, output [4:0] y_r3, output [3:0] y_r4, output [0:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire rk = rst;
  wire [7:0] o00, z00; ck111_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x(~(8'd215 < e)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck111_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(b), .x(((d | c) - (6 < a))), .o(o01), .z(z01));
  reg [4:0] r0;
  initial r0 = 16;
  always @(posedge clk) if (rst == 1'b1) r0 <= 5'd4; else begin if (a) r0 <= a; else if (b) r0 <= r0 + 1; end
  reg [0:0] r1;
  always @(posedge clk) case ({a, b}) 0: r1 <= ((a ^ a) ^ (z00 ? d : o00)); 1: r1 <= z00; 3: r1 <= ~r1; endcase
  reg [3:0] r2 = 6;
  always @(posedge ck2) begin if (a) r2 <= (b | (z00 >> 1)); else if (b) r2 <= r2 + 1; end
  reg [4:0] r3 = 17;
  always @(posedge rk or posedge clk) begin if (a) r3 <= ((z00 == 7) & c); if (rk) r3 <= 5'd30; end
  reg [3:0] r4;
  always @(negedge clk) if (rk) r4 <= 4'd3; else case ({a, b}) 0: r4 <= z01; 1: r4 <= z00; 3: r4 <= ~r4; endcase
  reg [0:0] r5;
  always @(negedge ck2 or posedge rst) if (rst & 1'b1) r5 <= 1'd0; else if (a) r5 <= o01;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= a; always @(posedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
