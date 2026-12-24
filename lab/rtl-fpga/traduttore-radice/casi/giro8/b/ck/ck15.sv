module ck15_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck15(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [3:0] y_r0, output [4:0] y_r1, output [15:0] y_r2, output [4:0] y_r3, output [7:0] y_r4, output [7:0] y_r5, output [7:0] y_r6, output [7:0] y_mq, output [7:0] y_ma);
  wire rk = rst;
  wire [7:0] o00, z00; ck15_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(({c, a} ? (a - 8'd211) : e)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck15_c0 u01 (.ck(ck2), .r(rst_n), .en(a), .x(z00), .o(o01), .z(z01));
  reg [3:0] r0;
  always @(negedge rst_n, posedge clk) if (rst_n == 1'b0) r0 <= 4'd1; else if (b) r0 <= ((c + a) & (b == r0));
  reg [4:0] r1;
  initial r1 = 23;
  always @(negedge clk) r1[3:0] <= 3;
  always @(posedge ck2) if (b) r1[4:4] <= ((b ^ r0) >> 1);
  reg [15:0] r2 = 49897;
  always @(posedge clk) r2[2:0] <= 3;
  always @(negedge clk) if (b) r2[15:3] <= (a - r0);
  reg [4:0] r3;
  always @(negedge clk, posedge rk) if (rk) r3 <= 5'd14; else if (a) r3 <= e;
  reg [7:0] r4;
  initial r4 = 42;
  always @(negedge clk) begin r4[2:0] <= (a | (r1 + r1)); if (a) r4[7:3] <= ((z00 == z01) < z00); end
  reg [7:0] r5;
  always @(posedge rst or posedge ck2) if (rst == 1'b1) r5 <= 8'd182; else case ({a, b}) 0: r5 <= r1; 1: r5 <= e; 3: r5 <= ~r5; endcase
  reg [7:0] r6;
  always @(posedge rk or posedge clk) if (rk) r6 <= 8'd209; else case (c[1:0]) 0: r6 <= ((z00 ^ c) ^ (a & r3)); 1: r6 <= (3 < (c + c)); 3: r6 <= ~r6; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ((r5 == o01) | (o00 < z01)); always @(posedge ck2) mq <= m[c[3:2]];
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
