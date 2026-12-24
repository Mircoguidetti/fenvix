module ck237_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 109;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck237(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_r0, output [15:0] y_r1, output [4:0] y_r2, output [7:0] y_r3, output [7:0] y_r4, output [7:0] y_mq);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck237_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(b), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck237_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x(((z00 ^ e) ? (e < b) : a)), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(posedge ck2) begin if (a) r0 <= (4'd8 & (b == z00)); else if (b) r0 <= r0 + 1; end
  reg [15:0] r1;
  always @(negedge ck2) if (~rst_n) r1 <= 16'd24846; else case (c[1:0]) 0: r1 <= 2; 1: r1 <= 4'd13; 3: r1 <= ~r1; endcase
  reg [4:0] r2;
  always @(posedge clk) if (~rj) r2 <= 5'd0; else if (b) r2 <= ((o01 & a) ? (e | e) : r0);
  reg [7:0] r3;
  always @(posedge clk) if (rk) r3 <= 8'd209; else begin if (a) r3 <= ((r2 == z01) & (b | r2)); else if (b) r3 <= r3 + 1; end
  reg [7:0] r4 = 36;
  always @(negedge rj, posedge clk) if (~rj) r4 <= 8'd93; else r4 <= ({r3, z00} == (z00 - e));
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= o01; always @(negedge clk) mq <= m[c[3:2]];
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
