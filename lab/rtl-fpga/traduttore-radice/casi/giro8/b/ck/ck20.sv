module ck20_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck20_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 7;
  always @(posedge ck or posedge r) if (r) o <= 6; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck20(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [4:0] y_r3, output [4:0] y_r4, output [4:0] y_r5, output [7:0] y_mq);
  wire ri = !rst_n;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck20_c0 #(3) u00 (.ck(ck2), .r(rst), .en(1'b1), .x(((c >> 1) - (b >> 1))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck20_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(a), .x({e, d}), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck20_c1 #(3) u10 (.ck(ck2), .r(rst_n), .en(1'b1), .x({z00, z00}), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck20_c1 u11 (.ck(ck2), .r(rst), .en(a), .x((o00 >> 1)), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(posedge rst, posedge ck2) if (rst & 1'b1) r0 <= 16'd26210; else case (c[1:0]) 0: r0 <= z10; 1: r0 <= (o01 ? c : (b + z10)); 3: r0 <= ~r0; endcase
  reg [3:0] r1;
  initial r1 = 11;
  always @(posedge ri, posedge ck2) begin if (b) r1 <= z00; if (ri) r1 <= 4'd12; end
  reg [4:0] r2 = 19;
  always @(negedge ck2) begin if (a) r2[3:0] <= e; if (a) r2[4:4] <= ((o01 + e) + (a & z11)); end
  reg [4:0] r3;
  always @(posedge rst, posedge clk) if (rst) r3 <= 5'd9; else r3 <= {z10, o00};
  reg [4:0] r4;
  always @(negedge clk) if (a) r4[2:0] <= ({r3, o01} | r0);
  always @(posedge clk) r4[4:3] <= z01;
  reg [4:0] r5;
  always @(negedge rst_n, posedge clk) if (!rst_n) r5 <= 5'd17; else begin if (a) r5 <= ({r3, o00} ^ b); else if (b) r5 <= r5 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= z11; always @(posedge ck2) mq <= m[c[3:2]];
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
