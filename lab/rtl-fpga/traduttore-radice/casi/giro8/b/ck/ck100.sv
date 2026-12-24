module ck100_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck100(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [4:0] y_r0, output [7:0] y_r1, output [3:0] y_r2, output [15:0] y_r3, output [0:0] y_r4, output [3:0] y_r5, output [7:0] y_r6);
  wire ri = ~(rst_n);
  wire [7:0] o00, z00; ck100_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x((a ^ {a, d})), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck100_c0 u01 (.ck(clk), .r(rst), .en(b), .x((~z00 == a)), .o(o01), .z(z01));
  reg [4:0] r0 = 9;
  always @(posedge ck2 or posedge ri) if (ri == 1) r0 <= 5'd10; else r0 <= ((a < c) & (c | e));
  reg [7:0] r1 = 183;
  always @(posedge ri or posedge clk) begin case ({a, b}) 0: r1 <= (~1 & b); 1: r1 <= ((o00 + r0) ^ (c + r0)); 3: r1 <= ~r1; endcase if (ri) r1 <= 8'd42; end
  reg [3:0] r2;
  always @(negedge clk) if (rst_n == 0) r2 <= 4'd11; else begin if (a) r2 <= (~1'd1 ^ b); else if (b) r2 <= r2 + 1; end
  reg [15:0] r3 = 19345;
  always @(negedge ck2) if (rst & 1'b1) r3 <= 16'd48414; else begin if (a) r3 <= (r1 | (e - z01)); else if (b) r3 <= r3 + 1; end
  reg [0:0] r4;
  initial r4 = 1;
  always @(negedge ck2, posedge rst) if (rst != 0) r4 <= 1'd0; else case ({a, b}) 0: r4 <= (d >> 1); 1: r4 <= ((d ^ r0) == (b ? r2 : z00)); 3: r4 <= ~r4; endcase
  reg [3:0] r5 = 7;
  always @(posedge clk) if (~rst_n) r5 <= 4'd12; else if (b) r5 <= r0;
  reg [7:0] r6;
  always @(posedge clk, negedge rst_n) if (!rst_n) r6 <= 8'd38; else begin if (a) r6 <= ((b + r1) ? (c >> 1) : (r4 | d)); else if (b) r6 <= r6 + 1; end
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
