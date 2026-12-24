module ck120_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck120_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 203;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck120(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [3:0] y_r0, output [15:0] y_r1, output [3:0] y_r2, output [3:0] y_r3, output [0:0] y_r4, output [15:0] y_r5, output [4:0] y_r6, output [7:0] y_mq);
  wire rk = rst;
  wire [7:0] o00, z00; ck120_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(b), .x(((d ^ b) - 4'd2)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck120_c0 u01 (.ck(ck2), .r(rst_n), .en(a), .x((d & o00)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck120_c1 #(3) u10 (.ck(ck2), .r(rst), .en(b), .x((o01 | ~o01)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck120_c1 #(3) u11 (.ck(ck2), .r(rst), .en(b), .x(((o00 >> 1) == z10)), .o(o11), .z(z11));
  reg [3:0] r0;
  always @(posedge clk) if (b) r0 <= b;
  reg [15:0] r1 = 53194;
  always @(negedge ck2) begin if (a) r1 <= ((o01 == a) - o00); else if (b) r1 <= r1 + 1; end
  reg [3:0] r2;
  always @(posedge ck2 or posedge rst) begin r2 <= a; if (rst) r2 <= 4'd2; end
  reg [3:0] r3;
  always @(negedge rst_n, posedge clk) if (!rst_n) r3 <= 4'd8; else case ({a, b}) 0: r3 <= ((8 + z01) - (a == e)); 1: r3 <= ((8'd205 + z00) + (o11 + r0)); 3: r3 <= ~r3; endcase
  reg [0:0] r4 = 1;
  always @(posedge rk, posedge clk) if (rk) r4 <= 1'd1; else begin if (a) r4 <= ((o10 & b) >> 1); else if (b) r4 <= r4 + 1; end
  reg [15:0] r5;
  always @(posedge rst or posedge clk) begin r5 <= b; if (rst) r5 <= 16'd53220; end
  reg [4:0] r6 = 30;
  always @(negedge ck2) if (!rst_n) r6 <= 5'd24; else begin if (a) r6 <= r0; else if (b) r6 <= r6 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((r3 | z10) & r2); always @(negedge ck2) mq <= m[c[3:2]];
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
