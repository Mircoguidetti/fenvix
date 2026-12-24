module ck34_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck34_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 55;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck34(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [0:0] y_r1, output [4:0] y_r2, output [3:0] y_r3, output [7:0] y_r4, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck34_c0 u00 (.ck(clk), .r(rst), .en(b), .x(a), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck34_c0 u01 (.ck(clk), .r(rst), .en(b), .x(((4'd9 == b) - 3)), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck34_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(b), .x(e), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck34_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x((o01 - z00)), .o(o11), .z(z11));
  reg [4:0] r0 = 7;
  always @(negedge clk) if (a) r0[1:0] <= o01;
  always @(negedge clk) if (a) r0[4:2] <= ((2 < o10) - (o00 - d));
  reg [0:0] r1;
  always @(posedge ck2, negedge rst_n) if (!rst_n || 1'b0) r1 <= 1'd0; else if (b) r1 <= {r0, c};
  reg [4:0] r2;
  always @(negedge ck2, negedge rst_n) if (!rst_n || 1'b0) r2 <= 5'd20; else case (c[1:0]) 0: r2 <= {r0, c}; 1: r2 <= ((r1 - 8'd123) | (r1 & a)); 3: r2 <= ~r2; endcase
  reg [3:0] r3;
  always @(posedge clk) if (!rj) r3 <= 4'd1; else case ({a, b}) 0: r3 <= 2; 1: r3 <= d; 3: r3 <= ~r3; endcase
  reg [7:0] r4;
  always @(negedge rj, negedge clk) if (!rj) r4 <= 8'd112; else if (b) r4 <= ~(o10 ? o10 : r1);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((8'd4 >> 1) >> 1); always @(negedge clk) mq <= m[c[3:2]];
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
