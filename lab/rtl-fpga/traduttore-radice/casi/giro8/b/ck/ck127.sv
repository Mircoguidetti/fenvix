module ck127_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 6;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck127_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 2;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck127(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [7:0] y_r0, output [4:0] y_r1, output [4:0] y_r2, output [15:0] y_r3, output [15:0] y_r4, output [4:0] y_r5);
  wire ri = !rst_n;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck127_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(e), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck127_c0 #(3) u01 (.ck(ck2), .r(rst), .en(b), .x((c ^ (3 ? c : e))), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck127_c1 u10 (.ck(ck2), .r(rst), .en(1'b1), .x(d), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck127_c1 #(3) u11 (.ck(clk), .r(rst), .en(b), .x(~(d - z10)), .o(o11), .z(z11));
  reg [7:0] r0;
  always @(posedge ri, posedge clk) if (ri == 1) r0 <= 8'd237; else r0 <= 7;
  reg [4:0] r1;
  always @(negedge clk) if (!rj) r1 <= 5'd31; else case (c[1:0]) 0: r1 <= ((c ^ d) & (d ? o10 : 1'd1)); 1: r1 <= (z11 & {a, c}); 3: r1 <= ~r1; endcase
  reg [4:0] r2;
  always @(posedge clk) if (rst & 1'b1) r2 <= 5'd5; else begin if (a) r2 <= o10; else if (b) r2 <= r2 + 1; end
  reg [15:0] r3 = 18484;
  always @(negedge clk, negedge rj) begin begin if (a) r3 <= o11; else if (b) r3 <= r3 + 1; end if (!rj) r3 <= 16'd60130; end
  reg [15:0] r4;
  initial r4 = 52663;
  always @(negedge rj or posedge clk) if (~rj) r4 <= 16'd51857; else r4 <= (c ^ (9 == o10));
  reg [4:0] r5 = 24;
  always @(posedge ck2) case ({a, b}) 0: r5 <= (a ? z00 : (a - a)); 1: r5 <= (r1 | (o00 ? b : z00)); 3: r5 <= ~r5; endcase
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
