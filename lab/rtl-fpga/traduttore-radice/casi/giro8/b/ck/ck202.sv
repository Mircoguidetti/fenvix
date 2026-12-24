module ck202_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 1;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck202_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 0; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck202(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [4:0] y_r0, output [0:0] y_r1, output [3:0] y_r2, output [3:0] y_r3, output [7:0] y_mq);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck202_c0 u00 (.ck(ck2), .r(rst_n), .en(b), .x(c), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck202_c0 #(3) u01 (.ck(clk), .r(rst), .en(1'b1), .x(8'd229), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck202_c1 u10 (.ck(ck2), .r(rst), .en(b), .x(d), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck202_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x((~(z01) ? (o00 == o00) : {o10, o10})), .o(o11), .z(z11));
  reg [4:0] r0;
  initial r0 = 0;
  always @(posedge ck2) if (rst_n == 0) r0 <= 5'd31; else r0 <= ~({o00, z11});
  reg [0:0] r1;
  always @(posedge clk) begin if (a) r1 <= ((o11 ^ 4) ^ (z11 | z11)); else if (b) r1 <= r1 + 1; end
  reg [3:0] r2 = 8;
  always @(negedge rst_n, posedge clk) if (rst_n == 1'b0) r2 <= 4'd6; else case ({a, b}) 0: r2 <= ((z01 < r0) == {o11, o10}); 1: r2 <= ((a | o00) == (o00 ? z01 : z10)); 3: r2 <= ~r2; endcase
  reg [3:0] r3 = 8;
  always @(negedge clk or negedge rj) if (~rj) r3 <= 4'd11; else begin if (a) r3 <= c; else if (b) r3 <= r3 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= o01; always @(posedge ck2) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
