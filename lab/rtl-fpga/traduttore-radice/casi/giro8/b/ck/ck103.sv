module ck103_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 7;
  always @(posedge ck or posedge r) if (r) o <= 0; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck103(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [3:0] y_r0, output [3:0] y_r1, output [0:0] y_r2, output [7:0] y_r3, output [15:0] y_r4, output [7:0] y_mq);
  wire [2:0] o00, z00; ck103_c0 #(3) u00 (.ck(ck2), .r(rst), .en(b), .x(((8'd207 & b) + c)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck103_c0 #(3) u01 (.ck(clk), .r(rst), .en(a), .x(({c, d} >> 1)), .o(o01), .z(z01));
  reg [3:0] r0 = 1;
  always @(posedge clk) if (b) r0 <= b;
  reg [3:0] r1 = 1;
  always @(posedge rst or negedge ck2) if (rst & 1'b1) r1 <= 4'd15; else if (a) r1 <= 1;
  reg [0:0] r2;
  always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1'd1; else begin if (a) r2 <= {z01, a}; else if (b) r2 <= r2 + 1; end
  reg [7:0] r3;
  always @(posedge rst, posedge ck2) if (rst & 1'b1) r3 <= 8'd64; else r3 <= e;
  reg [15:0] r4;
  initial r4 = 46425;
  always @(negedge clk) if (!rst_n || 1'b0) r4 <= 16'd50272; else if (b) r4 <= ((o00 - z01) & ~r1);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ({b, z00} < (z00 ? r1 : 4'd4)); always @(posedge ck2) mq <= m[c[3:2]];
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
