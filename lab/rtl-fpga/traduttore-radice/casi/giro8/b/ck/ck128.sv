module ck128_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 3; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck128(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [15:0] y_r0, output [15:0] y_r1, output [4:0] y_r2, output [15:0] y_r3, output [4:0] y_r4, output [15:0] y_r5, output [3:0] y_r6);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck128_c0 #(3) u00 (.ck(ck2), .r(rst), .en(b), .x(((e + a) >> 1)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck128_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(1'b1), .x(~(a & 0)), .o(o01), .z(z01));
  reg [15:0] r0 = 64131;
  always @(posedge ck2) if (rst == 1'b1) r0 <= 16'd32384; else begin if (a) r0 <= ~(7 >> 1); else if (b) r0 <= r0 + 1; end
  reg [15:0] r1 = 64810;
  always @(negedge rj or posedge ck2) begin case ({a, b}) 0: r1 <= (b == (c ? z00 : z01)); 1: r1 <= ((r0 & 1'd1) < {o00, a}); 3: r1 <= ~r1; endcase if (~rj) r1 <= 16'd26564; end
  reg [4:0] r2;
  always @(posedge rst, negedge clk) begin begin if (a) r2 <= ((o00 + r1) | (c - e)); else if (b) r2 <= r2 + 1; end if (rst == 1'b1) r2 <= 5'd15; end
  reg [15:0] r3;
  always @(posedge ck2, negedge rj) if (!rj) r3 <= 16'd60995; else r3 <= ((c ^ a) >> 1);
  reg [4:0] r4;
  always @(posedge ck2) case ({a, b}) 0: r4 <= {z01, o00}; 1: r4 <= ((o01 | r1) & c); 3: r4 <= ~r4; endcase
  reg [15:0] r5;
  always @(posedge clk or posedge ri) if (ri == 1) r5 <= 16'd57746; else begin if (a) r5 <= {r4, z01}; else if (b) r5 <= r5 + 1; end
  reg [3:0] r6;
  always @(posedge ck2) r6[2:0] <= z01;
  always @(negedge ck2) r6[3:3] <= ((d & 8'd13) < (a ^ r2));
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
