module ck259_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 3;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck259_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 4;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck259(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [3:0] y_r0, output [7:0] y_r1, output [7:0] y_r2, output [4:0] y_r3, output [7:0] y_r4, output [7:0] y_mq);
  wire [2:0] o00, z00; ck259_c0 #(3) u00 (.ck(clk), .r(rst), .en(a), .x(2), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck259_c0 u01 (.ck(clk), .r(rst_n), .en(1'b1), .x((3 ? (6 & c) : z00)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck259_c1 #(3) u10 (.ck(clk), .r(rst), .en(b), .x(((z00 & b) & ~(b))), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck259_c1 #(3) u11 (.ck(ck2), .r(rst), .en(1'b1), .x(z01), .o(o11), .z(z11));
  reg [3:0] r0 = 6;
  always @(negedge rst_n, posedge clk) if (!rst_n || 1'b0) r0 <= 4'd0; else if (a) r0 <= c;
  reg [7:0] r1;
  always @(negedge clk) if (!rst_n || 1'b0) r1 <= 8'd70; else begin if (a) r1 <= (c + (z01 ^ b)); else if (b) r1 <= r1 + 1; end
  reg [7:0] r2;
  always @(posedge ck2) if (rst & 1'b1) r2 <= 8'd159; else case (c[1:0]) 0: r2 <= z00; 1: r2 <= z11; 3: r2 <= ~r2; endcase
  reg [4:0] r3;
  always @(negedge clk) if (rst_n == 0) r3 <= 5'd13; else r3 <= c;
  reg [7:0] r4 = 86;
  always @(posedge rst, posedge clk) if (rst) r4 <= 8'd12; else if (a) r4 <= ((z00 & r0) & (z11 >> 1));
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ({r4, z11} == (o01 ^ o01)); always @(negedge clk) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
