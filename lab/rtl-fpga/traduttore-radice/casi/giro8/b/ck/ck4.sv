module ck4_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 114; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck4_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 199; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck4(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [15:0] y_r0, output [0:0] y_r1, output [7:0] y_r2, output [3:0] y_r3, output [15:0] y_r4);
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck4_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(1'b1), .x(((e ^ d) | ~5)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck4_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(8'd96), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck4_c1 u10 (.ck(ck2), .r(rst), .en(b), .x(o00), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck4_c1 u11 (.ck(clk), .r(rst), .en(b), .x(z00), .o(o11), .z(z11));
  reg [15:0] r0;
  initial r0 = 55957;
  always @(posedge rst or negedge clk) begin r0 <= r0; if (rst != 0) r0 <= 16'd45048; end
  reg [0:0] r1;
  always @(posedge clk, negedge rst_n) if (!rst_n || 1'b0) r1 <= 1'd1; else begin if (a) r1 <= ~(r0 & o10); else if (b) r1 <= r1 + 1; end
  reg [7:0] r2;
  always @(negedge clk) case (c[1:0]) 0: r2 <= (b ? (z01 < o10) : {z01, d}); 1: r2 <= (b & (c & d)); 3: r2 <= ~r2; endcase
  reg [3:0] r3;
  initial r3 = 9;
  always @(negedge clk or posedge rst) if (rst === 1'b1) r3 <= 4'd11; else begin if (a) r3 <= o01; else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  initial r4 = 44745;
  always @(posedge ck2) begin if (a) r4 <= (~r0 >> 1); else if (b) r4 <= r4 + 1; end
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
endmodule
