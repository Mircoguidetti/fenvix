module ck209_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 55; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck209_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 3; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck209(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [15:0] y_r3, output [15:0] y_r4, output [7:0] y_r5, output [0:0] y_r6, output [7:0] y_mq);
  wire ri = !rst_n;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck209_c0 u00 (.ck(ck2), .r(rst), .en(a), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck209_c0 u01 (.ck(clk), .r(rst), .en(a), .x(~(o00)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck209_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(b), .x({d, o01}), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck209_c1 #(3) u11 (.ck(ck2), .r(rst), .en(1'b1), .x({o10, o01}), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(negedge ck2 or posedge ri) begin r0 <= r0; if (ri == 1) r0 <= 1'd1; end
  reg [4:0] r1;
  always @(posedge clk or posedge ri) if (ri) r1 <= 5'd6; else r1 <= (z01 >> 1);
  reg [3:0] r2;
  always @(posedge clk) if (~rj) r2 <= 4'd14; else if (b) r2 <= {d, o10};
  reg [15:0] r3 = 21254;
  always @(posedge ck2) if (rst & 1'b1) r3 <= 16'd21227; else r3 <= ~(z10);
  reg [15:0] r4;
  always @(negedge rst_n or posedge clk) if (rst_n == 0) r4 <= 16'd38075; else r4 <= ((z01 & a) ? o00 : (z10 | b));
  reg [7:0] r5;
  always @(posedge ri or posedge ck2) if (ri == 1) r5 <= 8'd119; else if (b) r5 <= (r1 ^ ~(r4));
  reg [0:0] r6;
  always @(negedge rst_n or posedge ck2) if (rst_n == 0) r6 <= 1'd0; else if (b) r6 <= a;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((c | o01) == z00); always @(negedge clk) mq <= m[c[3:2]];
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
  assign y_r4 = r4;
  assign y_r5 = r5;
  assign y_r6 = r6;
  assign y_mq = mq;
endmodule
