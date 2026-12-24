module ck233_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 7;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck233_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 5;
  always @(posedge ck or negedge r) if (!r) o <= 7; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck233(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [3:0] y_r1, output [3:0] y_r2, output [0:0] y_r3, output [15:0] y_r4, output [7:0] y_r5, output [7:0] y_mq);
  wire ri = !rst_n;
  wire [2:0] o00, z00; ck233_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x({d, d}), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck233_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(b), .x(d), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck233_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(1'b1), .x(((e - 4'd15) < c)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck233_c1 #(3) u11 (.ck(ck2), .r(rst_n), .en(b), .x((a == (c & o10))), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(posedge ck2, negedge rst_n) if (!rst_n || 1'b0) r0 <= 16'd57267; else case ({a, b}) 0: r0 <= a; 1: r0 <= z01; 3: r0 <= ~r0; endcase
  reg [3:0] r1 = 4;
  always @(posedge ri or negedge ck2) if (ri) r1 <= 4'd13; else if (a) r1 <= a;
  reg [3:0] r2;
  always @(negedge ck2) if (rst_n == 1'b0) r2 <= 4'd13; else begin if (a) r2 <= ((e + z10) | z00); else if (b) r2 <= r2 + 1; end
  reg [0:0] r3;
  always @(posedge rst, posedge clk) if (rst == 1'b1) r3 <= 1'd0; else begin if (a) r3 <= ({z11, c} < ~(e)); else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  always @(posedge clk) if (a) r4 <= c;
  reg [7:0] r5;
  always @(posedge clk) r5[3:0] <= b;
  always @(negedge clk) r5[7:4] <= ((z10 >> 1) & r3);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= 1'd0; always @(negedge clk) mq <= m[c[3:2]];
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
