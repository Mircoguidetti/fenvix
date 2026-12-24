module ck27_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck27_c1 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 51; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck27(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_o10, output [7:0] y_z10, output [7:0] y_o11, output [7:0] y_z11, output [4:0] y_r0, output [3:0] y_r1, output [0:0] y_r2, output [15:0] y_r3);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck27_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(1'b1), .x(((e | 4) >> 1)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck27_c0 u01 (.ck(clk), .r(rst_n), .en(1'b1), .x(c), .o(o01), .z(z01));
  wire [7:0] o10, z10; ck27_c1 #(3) u10 (.ck(ck2), .r(rst), .en(1'b1), .x(0), .o(o10), .z(z10));
  wire [7:0] o11, z11; ck27_c1 u11 (.ck(clk), .r(rst), .en(1'b1), .x((d == ~2)), .o(o11), .z(z11));
  reg [4:0] r0;
  initial r0 = 30;
  always @(negedge rst_n, negedge clk) if (!rst_n) r0 <= 5'd28; else case (c[1:0]) 0: r0 <= (z10 & 1'd0); 1: r0 <= ((o01 ^ e) & {b, z01}); 3: r0 <= ~r0; endcase
  reg [3:0] r1;
  always @(posedge clk) if (rst === 1'b1) r1 <= 4'd9; else begin if (a) r1 <= (o01 < (c ? d : o00)); else if (b) r1 <= r1 + 1; end
  reg [0:0] r2 = 1;
  always @(posedge ck2) case ({a, b}) 0: r2 <= ((o00 & z10) - (r0 ? z00 : d)); 1: r2 <= c; 3: r2 <= ~r2; endcase
  reg [15:0] r3 = 31876;
  always @(negedge clk or negedge rj) if (~rj) r3 <= 16'd50244; else case (c[1:0]) 0: r3 <= e; 1: r3 <= o00; 3: r3 <= ~r3; endcase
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
endmodule
