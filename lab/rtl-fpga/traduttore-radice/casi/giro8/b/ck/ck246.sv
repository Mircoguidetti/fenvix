module ck246_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 3; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck246(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [4:0] y_r1, output [7:0] y_r2, output [0:0] y_r3, output [3:0] y_r4, output [7:0] y_r5);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck246_c0 u00 (.ck(ck2), .r(rst), .en(a), .x(((0 == e) | (d < b))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck246_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x((z00 < c)), .o(o01), .z(z01));
  reg [4:0] r0 = 25;
  always @(posedge ck2) r0 <= ~(d);
  reg [4:0] r1;
  always @(posedge ck2) begin if (a) r1 <= o00; else if (b) r1 <= r1 + 1; end
  reg [7:0] r2 = 210;
  always @(posedge rst, negedge ck2) if (rst != 0) r2 <= 8'd58; else begin if (a) r2 <= ((b | e) < (r1 - a)); else if (b) r2 <= r2 + 1; end
  reg [0:0] r3;
  always @(posedge clk, posedge rst) if (rst & 1'b1) r3 <= 1'd0; else case ({a, b}) 0: r3 <= d; 1: r3 <= z00; 3: r3 <= ~r3; endcase
  reg [3:0] r4 = 11;
  always @(negedge rst_n, negedge clk) if (rst_n == 1'b0) r4 <= 4'd6; else case ({a, b}) 0: r4 <= ((r3 | d) | r1); 1: r4 <= (4'd14 ^ (o01 ^ r1)); 3: r4 <= ~r4; endcase
  reg [7:0] r5 = 144;
  always @(negedge clk) if (~rst_n) r5 <= 8'd240; else case (c[1:0]) 0: r5 <= r2; 1: r5 <= ((r1 == 8'd32) < (r0 & b)); 3: r5 <= ~r5; endcase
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
endmodule
