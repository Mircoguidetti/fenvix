module ck234_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck234_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 252;
  always @(negedge ck or posedge r) if (r) o <= 175; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck234(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [7:0] y_r1, output [3:0] y_r2, output [15:0] y_r3, output [7:0] y_r4, output [7:0] y_r5, output [15:0] y_r6, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire [7:0] o00, z00; ck234_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck234_c0 u01 (.ck(clk), .r(rst_n), .en(a), .x((o00 >> 1)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck234_c1 u10 (.ck(ck2), .r(rst_n), .en(a), .x(o00), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck234_c1 u11 (.ck(clk), .r(rst), .en(b), .x(({e, o10} >> 1)), .o(o11), .z(z11));
  reg [0:0] r0;
  always @(negedge ck2) begin if (a) r0 <= ~(e); else if (b) r0 <= r0 + 1; end
  reg [7:0] r1;
  always @(posedge ck2) if (ri) r1 <= 8'd66; else begin if (a) r1 <= b; else if (b) r1 <= r1 + 1; end
  reg [3:0] r2;
  always @(posedge clk) if (~rst_n) r2 <= 4'd1; else begin if (a) r2 <= (o11 - (z00 ? o00 : o10)); else if (b) r2 <= r2 + 1; end
  reg [15:0] r3;
  always @(negedge clk) if (ri) r3 <= 16'd49404; else r3 <= ~(o11);
  reg [7:0] r4;
  always @(posedge clk) if (rst == 1'b1) r4 <= 8'd58; else begin if (a) r4 <= (~(a) + (0 & o10)); else if (b) r4 <= r4 + 1; end
  reg [7:0] r5;
  always @(posedge clk) if (rst == 1'b1) r5 <= 8'd22; else begin if (a) r5 <= (~(z10) ^ o11); else if (b) r5 <= r5 + 1; end
  reg [15:0] r6 = 15242;
  always @(posedge clk) begin if (a) r6 <= ((o00 - o11) ^ r5); else if (b) r6 <= r6 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= z00; always @(posedge ck2) mq <= m[c[3:2]];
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
