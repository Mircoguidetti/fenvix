module ck114_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 219; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck114_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 159; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck114(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [0:0] y_r0, output [3:0] y_r1, output [7:0] y_r2, output [3:0] y_r3, output [15:0] y_r4, output [15:0] y_r5);
  wire ri = ~(rst_n);
  wire [7:0] o00, z00; ck114_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(b), .x(((e + d) >> 1)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck114_c0 u01 (.ck(ck2), .r(rst), .en(a), .x(z00), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck114_c1 #(3) u10 (.ck(clk), .r(rst_n), .en(a), .x((1'd1 - ~e)), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck114_c1 #(3) u11 (.ck(clk), .r(rst_n), .en(a), .x(~o00), .o(o11), .z(z11));
  reg [0:0] r0 = 0;
  always @(posedge clk) if (rst_n == 1'b0) r0 <= 1'd0; else case (c[1:0]) 0: r0 <= 5; 1: r0 <= {b, d}; 3: r0 <= ~r0; endcase
  reg [3:0] r1 = 9;
  always @(posedge clk) if (b) r1 <= o01;
  reg [7:0] r2;
  initial r2 = 75;
  always @(negedge clk) if (ri) r2 <= 8'd23; else if (b) r2 <= (c < (r2 ^ o10));
  reg [3:0] r3 = 5;
  always @(negedge clk) if (!rst_n || 1'b0) r3 <= 4'd1; else begin if (a) r3 <= r2; else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  always @(posedge rst, negedge clk) if (rst != 0) r4 <= 16'd45163; else if (b) r4 <= ((e ^ o00) + (o11 < e));
  reg [15:0] r5 = 28063;
  always @(negedge rst_n or posedge ck2) if (~rst_n) r5 <= 16'd39707; else begin if (a) r5 <= z01; else if (b) r5 <= r5 + 1; end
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
