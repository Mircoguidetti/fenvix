module ck236_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 93;
  always @(posedge ck or posedge r) if (r) o <= 166; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck236(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [0:0] y_r3);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck236_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(c), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck236_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(z00), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(posedge ck2) r0 <= r0;
  reg [4:0] r1;
  always @(negedge ck2 or posedge ri) if (ri) r1 <= 5'd15; else if (b) r1 <= z01;
  reg [3:0] r2;
  always @(posedge rst, posedge clk) if (rst == 1'b1) r2 <= 4'd0; else case (c[1:0]) 0: r2 <= (e ? b : (r0 < 6)); 1: r2 <= (o00 - (z01 - z01)); 3: r2 <= ~r2; endcase
  reg [0:0] r3;
  always @(negedge clk, posedge ri) if (ri == 1) r3 <= 1'd0; else case ({a, b}) 0: r3 <= a; 1: r3 <= ((b - o00) < r0); 3: r3 <= ~r3; endcase
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
endmodule
