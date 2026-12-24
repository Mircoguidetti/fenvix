module ck25_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 145; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck25(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [15:0] y_r1, output [0:0] y_r2, output [4:0] y_r3, output [0:0] y_r4, output [3:0] y_r5);
  wire [7:0] o00, z00; ck25_c0 #(3) u00 (.ck(ck2), .r(rst), .en(1'b1), .x(4'd4), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck25_c0 u01 (.ck(clk), .r(rst_n), .en(a), .x(1), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(posedge ck2) if (rst === 1'b1) r0 <= 1'd0; else case ({a, b}) 0: r0 <= 1; 1: r0 <= a; 3: r0 <= ~r0; endcase
  reg [15:0] r1 = 63208;
  always @(negedge rst_n, posedge clk) if (~rst_n) r1 <= 16'd253; else r1 <= ~{d, r1};
  reg [0:0] r2;
  initial r2 = 0;
  always @(posedge clk) if (!rst_n) r2 <= 1'd1; else if (a) r2 <= ((b | b) == (r0 & b));
  reg [4:0] r3;
  always @(posedge rst or posedge clk) if (rst == 1'b1) r3 <= 5'd26; else r3 <= (r1 & r1);
  reg [0:0] r4;
  initial r4 = 1;
  always @(posedge clk) if (rst & 1'b1) r4 <= 1'd1; else if (b) r4 <= {r4, z00};
  reg [3:0] r5 = 5;
  always @(posedge ck2) if (b) r5 <= (~1'd1 == d);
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
