module ck113_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck or negedge r) if (!r) o <= 241; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck113_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 5;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck113(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [3:0] y_r0, output [7:0] y_r1, output [4:0] y_r2, output [15:0] y_r3, output [15:0] y_r4, output [0:0] y_r5);
  wire [7:0] o00, z00; ck113_c0 u00 (.ck(clk), .r(rst_n), .en(1'b1), .x(c), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck113_c0 #(3) u01 (.ck(ck2), .r(rst), .en(b), .x(8'd18), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck113_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(a), .x(((1'd1 == b) + {a, o01})), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck113_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x(o10), .o(o11), .z(z11));
  reg [3:0] r0 = 15;
  always @(posedge clk) case ({a, b}) 0: r0 <= 1'd0; 1: r0 <= ~(e < z10); 3: r0 <= ~r0; endcase
  reg [7:0] r1;
  initial r1 = 235;
  always @(posedge clk) case ({a, b}) 0: r1 <= (z01 + z00); 1: r1 <= ~(e ? z00 : e); 3: r1 <= ~r1; endcase
  reg [4:0] r2;
  always @(posedge clk) begin if (a) r2[0:0] <= ((e < z11) & o01); if (b) r2[4:1] <= {b, z01}; end
  reg [15:0] r3;
  initial r3 = 59372;
  always @(posedge clk) case ({a, b}) 0: r3 <= ({z01, z10} | (o11 ^ o11)); 1: r3 <= (o01 & (o00 == r1)); 3: r3 <= ~r3; endcase
  reg [15:0] r4 = 33510;
  always @(posedge ck2 or posedge rst) if (rst & 1'b1) r4 <= 16'd8465; else r4 <= ((o00 - 5) + o10);
  reg [0:0] r5 = 0;
  always @(posedge ck2) r5 <= o00;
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
