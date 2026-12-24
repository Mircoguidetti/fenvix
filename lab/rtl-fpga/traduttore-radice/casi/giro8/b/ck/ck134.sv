module ck134_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 7;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck134_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 2; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck134(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [0:0] y_r0, output [0:0] y_r1, output [7:0] y_r2, output [3:0] y_r3, output [7:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck134_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x((8 + (e ^ e))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck134_c0 #(3) u01 (.ck(clk), .r(rst), .en(1'b1), .x(((z00 >> 1) & c)), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck134_c1 #(3) u10 (.ck(clk), .r(rst), .en(b), .x(((o00 - 2) == z01)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck134_c1 u11 (.ck(clk), .r(rst), .en(1'b1), .x(c), .o(o11), .z(z11));
  reg [0:0] r0 = 0;
  always @(negedge ck2) begin if (a) r0 <= d; else if (b) r0 <= r0 + 1; end
  reg [0:0] r1;
  always @(posedge clk or posedge rst) begin if (a) r1 <= ({o01, z01} ? (o10 - d) : {r0, d}); if (rst & 1'b1) r1 <= 1'd0; end
  reg [7:0] r2 = 174;
  always @(posedge rst or posedge clk) begin case (c[1:0]) 0: r2 <= d; 1: r2 <= ~(r0 | o01); 3: r2 <= ~r2; endcase if (rst == 1'b1) r2 <= 8'd92; end
  reg [3:0] r3 = 12;
  always @(posedge ck2) case (c[1:0]) 0: r3 <= ~r0; 1: r3 <= o01; 3: r3 <= ~r3; endcase
  reg [7:0] r4 = 250;
  always @(negedge clk) if (!rj) r4 <= 8'd57; else r4 <= d;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((o11 ? d : r2) ? r1 : (o00 & o00)); always @(negedge ck2) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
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
  assign y_ma = ma;
endmodule
