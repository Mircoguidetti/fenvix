module ck8_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck8(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [15:0] y_r0, output [7:0] y_r1, output [4:0] y_r2, output [3:0] y_r3, output [3:0] y_r4, output [7:0] y_r5, output [7:0] y_mq);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [2:0] o00, z00; ck8_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(a), .x(~(e < d)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck8_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x((a - 1'd1)), .o(o01), .z(z01));
  reg [15:0] r0;
  always @(posedge rst or posedge clk) begin if (b) r0 <= (~r0 - (a >> 1)); if (rst & 1'b1) r0 <= 16'd49912; end
  reg [7:0] r1 = 206;
  always @(posedge clk or posedge rst) if (rst == 1'b1) r1 <= 8'd68; else case ({a, b}) 0: r1 <= ~(z00 + 8); 1: r1 <= ((o01 < c) & ~8'd224); 3: r1 <= ~r1; endcase
  reg [4:0] r2;
  initial r2 = 1;
  always @(negedge clk) if (b) r2[3:0] <= {r1, z01};
  always @(posedge clk) if (a) r2[4:4] <= b;
  reg [3:0] r3;
  always @(posedge clk) if (b) r3[1:0] <= ((b == b) >> 1);
  always @(posedge ck2) r3[3:2] <= (o01 >> 1);
  reg [3:0] r4;
  always @(negedge ck2) begin if (b) r4[0:0] <= (r2 ? (e ? r3 : z01) : {z01, d}); r4[3:1] <= (z00 - r2); end
  reg [7:0] r5;
  always @(posedge clk) if (b) r5[4:0] <= r0;
  always @(negedge clk) if (a) r5[7:5] <= ((r1 >> 1) >> 1);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= 7; always @(negedge clk) mq <= m[c[3:2]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_r5 = r5;
  assign y_mq = mq;
endmodule
