module ck3_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 222;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck3_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 192;
  always @(posedge ck or negedge r) if (!r) o <= 4; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck3(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [15:0] y_r0, output [7:0] y_r1, output [4:0] y_r2, output [4:0] y_r3, output [15:0] y_r4);
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck3_c0 #(3) u00 (.ck(clk), .r(rst), .en(a), .x(d), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck3_c0 u01 (.ck(clk), .r(rst), .en(b), .x({d, z00}), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck3_c1 u10 (.ck(ck2), .r(rst_n), .en(a), .x({o01, c}), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck3_c1 u11 (.ck(ck2), .r(rst), .en(a), .x(o00), .o(o11), .z(z11));
  reg [15:0] r0;
  always @(negedge rst_n, negedge clk) if (rst_n == 0) r0 <= 16'd20683; else case (c[1:0]) 0: r0 <= ((z10 | z10) + (z00 ^ o11)); 1: r0 <= a; 3: r0 <= ~r0; endcase
  reg [7:0] r1;
  initial r1 = 172;
  always @(posedge clk) case ({a, b}) 0: r1 <= ((b - z10) ^ (o01 - e)); 1: r1 <= 3; 3: r1 <= ~r1; endcase
  reg [4:0] r2;
  initial r2 = 12;
  always @(posedge clk) r2[3:0] <= o10;
  always @(posedge ck2) if (b) r2[4:4] <= ({z01, z10} - o00);
  reg [4:0] r3 = 23;
  always @(posedge ck2) begin if (a) r3[2:0] <= 8'd135; if (a) r3[4:3] <= (z00 < (r1 ^ r1)); end
  reg [15:0] r4;
  initial r4 = 24918;
  always @(posedge clk) if (rst_n == 0) r4 <= 16'd21899; else begin if (a) r4 <= ({z11, d} & ~z00); else if (b) r4 <= r4 + 1; end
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
