module ck116_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 2;
  always @(posedge ck or negedge r) if (!r) o <= 7; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck116(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [15:0] y_r0, output [0:0] y_r1, output [3:0] y_r2, output [7:0] y_r3, output [15:0] y_r4, output [15:0] y_r5, output [3:0] y_r6);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck116_c0 #(3) u00 (.ck(ck2), .r(rst), .en(a), .x((0 ^ (0 == a))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck116_c0 #(3) u01 (.ck(clk), .r(rst), .en(a), .x(c), .o(o01), .z(z01));
  reg [15:0] r0;
  initial r0 = 29065;
  always @(posedge clk, negedge rj) if (~rj) r0 <= 16'd42799; else case (c[1:0]) 0: r0 <= o01; 1: r0 <= (8'd213 ? a : e); 3: r0 <= ~r0; endcase
  reg [0:0] r1;
  always @(posedge ri, negedge clk) if (ri == 1) r1 <= 1'd0; else r1 <= ((r1 ? z00 : r0) == c);
  reg [3:0] r2;
  always @(posedge clk, negedge rj) begin case ({a, b}) 0: r2 <= c; 1: r2 <= ((2 >> 1) < (c < c)); 3: r2 <= ~r2; endcase if (~rj) r2 <= 4'd6; end
  reg [7:0] r3;
  initial r3 = 143;
  always @(posedge clk, negedge rj) begin if (b) r3 <= ~(o01 >> 1); if (~rj) r3 <= 8'd81; end
  reg [15:0] r4;
  initial r4 = 37255;
  always @(posedge clk) case (c[1:0]) 0: r4 <= ((e ? o00 : r3) + (c ^ r0)); 1: r4 <= r2; 3: r4 <= ~r4; endcase
  reg [15:0] r5;
  always @(posedge rst or posedge clk) begin case (c[1:0]) 0: r5 <= ((b == r3) ? (o00 ^ r3) : d); 1: r5 <= (e ^ (e ? 0 : o00)); 3: r5 <= ~r5; endcase if (rst) r5 <= 16'd57034; end
  reg [3:0] r6 = 1;
  always @(posedge clk) if (a) r6 <= (~9 & (z00 | o01));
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
  assign y_r6 = r6;
endmodule
