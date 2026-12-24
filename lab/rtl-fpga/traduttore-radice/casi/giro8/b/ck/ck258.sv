module ck258_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 4;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck258(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [3:0] y_r0, output [15:0] y_r1, output [4:0] y_r2, output [0:0] y_r3, output [3:0] y_r4);
  wire ri = ~rst_n;
  wire [2:0] o00, z00; ck258_c0 u00 (.ck(clk), .r(rst), .en(a), .x((b ^ d)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck258_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x({e, c}), .o(o01), .z(z01));
  reg [3:0] r0 = 10;
  always @(posedge clk) begin if (b) r0[2:0] <= z00; if (b) r0[3:3] <= c; end
  reg [15:0] r1;
  always @(posedge ck2) begin if (a) r1 <= a; else if (b) r1 <= r1 + 1; end
  reg [4:0] r2;
  always @(posedge ck2 or posedge ri) if (ri) r2 <= 5'd2; else r2 <= r0;
  reg [0:0] r3 = 1;
  always @(posedge rst or posedge clk) if (rst != 0) r3 <= 1'd0; else case ({a, b}) 0: r3 <= e; 1: r3 <= 8'd231; 3: r3 <= ~r3; endcase
  reg [3:0] r4;
  always @(posedge ri, posedge ck2) if (ri) r4 <= 4'd6; else case (c[1:0]) 0: r4 <= b; 1: r4 <= r1; 3: r4 <= ~r4; endcase
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
endmodule
