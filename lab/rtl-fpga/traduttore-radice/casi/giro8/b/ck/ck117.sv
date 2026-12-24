module ck117_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 78; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck117_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck117(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [4:0] y_r0, output [15:0] y_r1, output [4:0] y_r2, output [4:0] y_r3, output [15:0] y_r4, output [7:0] y_r5, output [7:0] y_mq);
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck117_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(a), .x(((8 & b) ^ b)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck117_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x(((8'd127 | a) + (c < z00))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck117_c1 #(3) u10 (.ck(ck2), .r(rst_n), .en(a), .x(z00), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck117_c1 #(3) u11 (.ck(clk), .r(rst), .en(a), .x(((z00 ^ z10) - (o10 == o00))), .o(o11), .z(z11));
  reg [4:0] r0;
  initial r0 = 6;
  always @(posedge clk) if (rst & 1'b1) r0 <= 5'd30; else case (c[1:0]) 0: r0 <= z10; 1: r0 <= ~4'd14; 3: r0 <= ~r0; endcase
  reg [15:0] r1;
  initial r1 = 62785;
  always @(negedge rst_n, posedge clk) begin case (c[1:0]) 0: r1 <= z00; 1: r1 <= d; 3: r1 <= ~r1; endcase if (rst_n == 0) r1 <= 16'd15145; end
  reg [4:0] r2 = 2;
  always @(posedge clk) r2 <= z10;
  reg [4:0] r3;
  always @(posedge rst or posedge clk) if (rst == 1'b1) r3 <= 5'd30; else if (a) r3 <= ((o11 + r1) ^ z01);
  reg [15:0] r4 = 27207;
  always @(posedge ck2) r4 <= o01;
  reg [7:0] r5 = 146;
  always @(posedge ck2 or negedge rj) if (!rj) r5 <= 8'd1; else begin if (a) r5 <= z11; else if (b) r5 <= r5 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((c == z11) ^ o10); always @(posedge ck2) mq <= m[c[3:2]];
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
