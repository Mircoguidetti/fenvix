module ck207_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 39;
  always @(negedge ck or negedge r) if (!r) o <= 77; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck207_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(negedge ck or negedge r) if (!r) o <= 5; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck207(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [15:0] y_r1, output [0:0] y_r2, output [3:0] y_r3, output [0:0] y_r4, output [7:0] y_r5, output [7:0] y_mq);
  wire [7:0] o00, z00; ck207_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(b), .x(a), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck207_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x((c + (b | e))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck207_c1 #(3) u10 (.ck(clk), .r(rst), .en(1'b1), .x(((d < z00) - (c ^ 8'd211))), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck207_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x(o00), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(posedge clk) r0 <= ((7 - 1'd1) >> 1);
  reg [15:0] r1;
  always @(negedge clk or posedge rst) begin r1 <= 4'd13; if (rst == 1'b1) r1 <= 16'd6189; end
  reg [0:0] r2;
  always @(posedge rst or posedge ck2) if (rst) r2 <= 1'd1; else r2 <= 0;
  reg [3:0] r3;
  always @(posedge clk) if (b) r3 <= (o10 | {o00, o10});
  reg [0:0] r4 = 1;
  always @(negedge rst_n or negedge clk) if (!rst_n || 1'b0) r4 <= 1'd0; else if (b) r4 <= a;
  reg [7:0] r5;
  always @(posedge clk, negedge rst_n) if (rst_n == 1'b0) r5 <= 8'd56; else if (b) r5 <= 0;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= b; always @(posedge ck2) mq <= m[c[3:2]];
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
