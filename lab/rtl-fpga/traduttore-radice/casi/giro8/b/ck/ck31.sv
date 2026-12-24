module ck31_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 48;
  always @(posedge ck or negedge r) if (!r) o <= 92; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck31_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 248; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck31(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [7:0] y_r0, output [7:0] y_r1, output [0:0] y_r2, output [15:0] y_r3, output [7:0] y_mq);
  wire [7:0] o00, z00; ck31_c0 u00 (.ck(ck2), .r(rst_n), .en(b), .x((a == (9 >> 1))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck31_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x(((a < a) + (a ^ e))), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck31_c1 u10 (.ck(clk), .r(rst), .en(a), .x((8'd161 | {o00, c})), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck31_c1 u11 (.ck(clk), .r(rst_n), .en(1'b1), .x(({o10, o00} - a)), .o(o11), .z(z11));
  reg [7:0] r0 = 210;
  always @(posedge clk) begin if (a) r0[1:0] <= ({z01, a} < z10); if (a) r0[7:2] <= o00; end
  reg [7:0] r1 = 142;
  always @(posedge rst, negedge clk) if (rst === 1'b1) r1 <= 8'd98; else r1 <= d;
  reg [0:0] r2;
  always @(posedge clk or posedge rst) begin begin if (a) r2 <= ~(z00 | d); else if (b) r2 <= r2 + 1; end if (rst === 1'b1) r2 <= 1'd1; end
  reg [15:0] r3 = 59535;
  always @(negedge ck2) case ({a, b}) 0: r3 <= c; 1: r3 <= (~o11 + (r0 == 0)); 3: r3 <= ~r3; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= z01; always @(posedge ck2) mq <= m[c[3:2]];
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
