module ck215_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck215_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck215(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [3:0] y_r0, output [3:0] y_r1, output [3:0] y_r2, output [3:0] y_r3, output [7:0] y_r4, output [7:0] y_r5, output [7:0] y_mq);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck215_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x((a & c)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck215_c0 #(3) u01 (.ck(clk), .r(rst), .en(a), .x(c), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck215_c1 u10 (.ck(clk), .r(rst), .en(1'b1), .x((o01 + 9)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck215_c1 #(3) u11 (.ck(ck2), .r(rst), .en(a), .x((z10 < a)), .o(o11), .z(z11));
  reg [3:0] r0 = 4;
  always @(posedge clk) begin if (b) r0[2:0] <= ((z11 - o11) & o10); if (b) r0[3:3] <= o01; end
  reg [3:0] r1 = 15;
  always @(posedge clk, posedge rst) if (rst) r1 <= 4'd8; else if (a) r1 <= b;
  reg [3:0] r2;
  always @(negedge rj, posedge clk) if (!rj) r2 <= 4'd11; else r2 <= ~(4'd9);
  reg [3:0] r3 = 0;
  always @(posedge ck2) if (rst == 1'b1) r3 <= 4'd12; else r3 <= {o01, c};
  reg [7:0] r4;
  always @(posedge ck2, negedge rj) if (~rj) r4 <= 8'd178; else begin if (a) r4 <= ((r2 + 4) - {e, e}); else if (b) r4 <= r4 + 1; end
  reg [7:0] r5;
  always @(posedge clk) if (rst_n == 0) r5 <= 8'd228; else begin if (a) r5 <= {o01, r0}; else if (b) r5 <= r5 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= (2 ? (r4 ^ r4) : {d, z10}); always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
