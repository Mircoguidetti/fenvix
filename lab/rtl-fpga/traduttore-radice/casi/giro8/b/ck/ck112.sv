module ck112_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 4; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck112(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_r0, output [15:0] y_r1, output [7:0] y_r2, output [4:0] y_r3, output [3:0] y_r4, output [15:0] y_r5);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck112_c0 u00 (.ck(clk), .r(rst_n), .en(b), .x(c), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck112_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(1'b1), .x(1'd0), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(negedge clk) begin r0[2:0] <= {b, e}; if (b) r0[7:3] <= b; end
  reg [15:0] r1 = 30853;
  always @(negedge clk) if (ri == 1) r1 <= 16'd31119; else if (a) r1 <= ((e == a) == r1);
  reg [7:0] r2;
  initial r2 = 120;
  always @(posedge clk) case ({a, b}) 0: r2 <= ((2 ? o01 : o00) < ~d); 1: r2 <= (8 == (d >> 1)); 3: r2 <= ~r2; endcase
  reg [4:0] r3;
  initial r3 = 6;
  always @(posedge clk) begin if (a) r3 <= ((e & 8) - (b & o01)); else if (b) r3 <= r3 + 1; end
  reg [3:0] r4 = 14;
  always @(negedge clk) if (a) r4 <= ~~4'd11;
  reg [15:0] r5;
  always @(posedge clk) if (a) r5 <= (o00 | (r2 | r1));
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
