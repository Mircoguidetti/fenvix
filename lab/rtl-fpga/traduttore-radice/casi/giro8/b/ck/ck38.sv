module ck38_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck38(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [3:0] y_r0, output [15:0] y_r1, output [0:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [0:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck38_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(b), .x(((5 & d) < (b ? b : a))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck38_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x({z00, z00}), .o(o01), .z(z01));
  reg [3:0] r0;
  initial r0 = 11;
  always @(posedge ck2) if (ri) r0 <= 4'd12; else case (c[1:0]) 0: r0 <= o00; 1: r0 <= z00; 3: r0 <= ~r0; endcase
  reg [15:0] r1;
  always @(negedge clk, negedge rst_n) if (rst_n == 0) r1 <= 16'd48812; else case (c[1:0]) 0: r1 <= ((8 < 1'd1) + r0); 1: r1 <= z00; 3: r1 <= ~r1; endcase
  reg [0:0] r2;
  always @(posedge clk or negedge rst_n) if (rst_n == 1'b0) r2 <= 1'd1; else case ({a, b}) 0: r2 <= (o01 | o00); 1: r2 <= z01; 3: r2 <= ~r2; endcase
  reg [7:0] r3 = 120;
  always @(posedge ck2, posedge ri) if (ri) r3 <= 8'd26; else if (a) r3 <= 5;
  reg [3:0] r4;
  initial r4 = 7;
  always @(negedge clk) if (ri) r4 <= 4'd3; else case ({a, b}) 0: r4 <= r0; 1: r4 <= {e, a}; 3: r4 <= ~r4; endcase
  reg [0:0] r5;
  always @(negedge rst_n, negedge clk) if (rst_n == 1'b0) r5 <= 1'd1; else case (c[1:0]) 0: r5 <= ((5 < z00) ? (3 | r0) : b); 1: r5 <= e; 3: r5 <= ~r5; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((8 == z00) == r5); always @(negedge ck2) mq <= m[c[3:2]];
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
