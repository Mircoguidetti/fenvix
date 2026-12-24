module ck9_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck9_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 97; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck9(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [3:0] y_r1, output [7:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [3:0] y_r5, output [15:0] y_r6, output [7:0] y_mq);
  wire rk = rst;
  wire [7:0] o00, z00; ck9_c0 u00 (.ck(clk), .r(rst), .en(a), .x(3), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck9_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(b), .x(1'd1), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck9_c1 #(3) u10 (.ck(ck2), .r(rst), .en(1'b1), .x((b - (b | 4'd10))), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck9_c1 #(3) u11 (.ck(ck2), .r(rst), .en(b), .x((z01 | e)), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge clk or posedge rk) begin r0 <= o11; if (rk) r0 <= 5'd20; end
  reg [3:0] r1 = 0;
  always @(posedge clk) begin if (a) r1[1:0] <= (o00 | o01); if (b) r1[3:2] <= ~(z00 >> 1); end
  reg [7:0] r2;
  initial r2 = 183;
  always @(negedge rst_n, negedge clk) if (rst_n == 0) r2 <= 8'd16; else begin if (a) r2 <= ~(5 + o10); else if (b) r2 <= r2 + 1; end
  reg [7:0] r3 = 255;
  always @(posedge ck2) case ({a, b}) 0: r3 <= (a == z11); 1: r3 <= (d - r0); 3: r3 <= ~r3; endcase
  reg [3:0] r4 = 6;
  always @(posedge rst or posedge clk) if (rst) r4 <= 4'd5; else if (a) r4 <= ((z11 + 7) ? e : (r0 - o10));
  reg [3:0] r5;
  initial r5 = 7;
  always @(posedge clk) if (rst == 1'b1) r5 <= 4'd0; else if (a) r5 <= o11;
  reg [15:0] r6 = 21893;
  always @(posedge rst, posedge clk) if (rst) r6 <= 16'd20582; else begin if (a) r6 <= r4; else if (b) r6 <= r6 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= z10; always @(posedge ck2) mq <= m[c[3:2]];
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
