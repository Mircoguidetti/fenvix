module ck11_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 242;
  always @(negedge ck or posedge r) if (r) o <= 106; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck11(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [4:0] y_r0, output [7:0] y_r1, output [15:0] y_r2, output [3:0] y_r3, output [15:0] y_r4, output [7:0] y_mq);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck11_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(b), .x((a < (d + b))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck11_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(c), .o(o01), .z(z01));
  reg [4:0] r0 = 28;
  always @(negedge clk) r0[0:0] <= a;
  always @(posedge clk) r0[4:1] <= ((z00 >> 1) ^ (0 < o00));
  reg [7:0] r1 = 42;
  always @(posedge rst or posedge clk) if (rst === 1'b1) r1 <= 8'd232; else begin if (a) r1 <= (o01 | b); else if (b) r1 <= r1 + 1; end
  reg [15:0] r2;
  initial r2 = 33439;
  always @(negedge clk) if (a) r2[14:0] <= d;
  always @(negedge clk) if (b) r2[15:15] <= ((8'd233 & a) & e);
  reg [3:0] r3 = 7;
  always @(negedge rst_n, posedge clk) if (~rst_n) r3 <= 4'd8; else case ({a, b}) 0: r3 <= 8'd234; 1: r3 <= d; 3: r3 <= ~r3; endcase
  reg [15:0] r4;
  always @(posedge rst or posedge ck2) if (rst & 1'b1) r4 <= 16'd48974; else if (b) r4 <= o00;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= b; always @(posedge ck2) mq <= m[c[3:2]];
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
endmodule
