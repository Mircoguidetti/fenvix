module ck14_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck or posedge r) if (r) o <= 137; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck14(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [15:0] y_r5, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire rk = rst;
  wire [7:0] o00, z00; ck14_c0 u00 (.ck(clk), .r(rst_n), .en(a), .x(((8'd246 ^ a) == b)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck14_c0 u01 (.ck(clk), .r(rst), .en(a), .x(d), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(posedge clk) r0 <= ((z00 - z01) >> 1);
  reg [0:0] r1;
  always @(posedge rk or negedge clk) if (rk) r1 <= 1'd1; else case (c[1:0]) 0: r1 <= z00; 1: r1 <= o00; 3: r1 <= ~r1; endcase
  reg [0:0] r2;
  always @(posedge clk or negedge rst_n) begin r2 <= (a == z01); if (~rst_n) r2 <= 1'd0; end
  reg [7:0] r3;
  always @(posedge clk) case (c[1:0]) 0: r3 <= (4'd8 - d); 1: r3 <= ((r2 + r0) == (b + a)); 3: r3 <= ~r3; endcase
  reg [3:0] r4;
  always @(negedge ck2) case ({a, b}) 0: r4 <= ~r1; 1: r4 <= ((8 | c) == (o01 | r2)); 3: r4 <= ~r4; endcase
  reg [15:0] r5 = 45029;
  always @(negedge clk) if (rk) r5 <= 16'd11573; else case (c[1:0]) 0: r5 <= (1 ? a : (r1 ? 1'd0 : r0)); 1: r5 <= ((r0 == r2) ^ (r1 & o01)); 3: r5 <= ~r5; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((z01 & r3) & {r3, r2}); always @(negedge ck2) mq <= m[c[3:2]];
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
endmodule
