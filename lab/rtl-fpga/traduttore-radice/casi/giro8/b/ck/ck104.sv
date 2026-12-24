module ck104_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 247;
  always @(posedge ck or posedge r) if (r) o <= 42; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck104_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck104(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [7:0] y_r3, output [7:0] y_r4, output [15:0] y_r5);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck104_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(1'b1), .x((~a ? (d ^ e) : {b, d})), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck104_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(e), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck104_c1 u10 (.ck(ck2), .r(rst_n), .en(b), .x(o00), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck104_c1 u11 (.ck(ck2), .r(rst), .en(b), .x(((o10 & c) ? (z01 | o00) : (9 - d))), .o(o11), .z(z11));
  reg [4:0] r0;
  always @(posedge clk, posedge ri) begin case ({a, b}) 0: r0 <= ~~o11; 1: r0 <= (~z10 + z10); 3: r0 <= ~r0; endcase if (ri == 1) r0 <= 5'd22; end
  reg [3:0] r1;
  always @(negedge clk) if (rk) r1 <= 4'd13; else r1 <= d;
  reg [4:0] r2 = 6;
  always @(posedge ck2, posedge rst) begin if (a) r2 <= ~~r2; if (rst == 1'b1) r2 <= 5'd1; end
  reg [7:0] r3;
  always @(posedge clk) if (rst_n == 0) r3 <= 8'd215; else begin if (a) r3 <= ((o10 ? 1'd0 : z01) & (1'd0 | o00)); else if (b) r3 <= r3 + 1; end
  reg [7:0] r4 = 198;
  always @(posedge clk) if (!rj) r4 <= 8'd198; else case ({a, b}) 0: r4 <= ((z10 == o00) ^ (4'd9 >> 1)); 1: r4 <= ({b, a} ? (o00 ^ z00) : (6 | 1'd0)); 3: r4 <= ~r4; endcase
  reg [15:0] r5 = 22659;
  always @(posedge ck2) if (rst == 1'b1) r5 <= 16'd9495; else if (a) r5 <= o10;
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
endmodule
