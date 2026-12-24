module ck230_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 55;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck230(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_r0, output [4:0] y_r1, output [4:0] y_r2, output [3:0] y_r3, output [7:0] y_r4, output [15:0] y_r5, output [3:0] y_r6);
  wire ri = ~rst_n;
  wire [7:0] o00, z00; ck230_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(((d - a) >> 1)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck230_c0 u01 (.ck(ck2), .r(rst), .en(a), .x(((1'd0 + 4) == (e >> 1))), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(negedge clk, posedge rst) if (rst & 1'b1) r0 <= 8'd219; else r0 <= e;
  reg [4:0] r1;
  always @(posedge clk or posedge rst) if (rst & 1'b1) r1 <= 5'd21; else if (a) r1 <= ~(b);
  reg [4:0] r2 = 15;
  always @(negedge rst_n, posedge ck2) if (rst_n == 0) r2 <= 5'd20; else r2 <= ~((r1 < r1));
  reg [3:0] r3;
  initial r3 = 0;
  always @(posedge clk) if (!rst_n || 1'b0) r3 <= 4'd2; else begin if (a) r3 <= e; else if (b) r3 <= r3 + 1; end
  reg [7:0] r4;
  always @(posedge rst or posedge clk) if (rst != 0) r4 <= 8'd231; else case ({a, b}) 0: r4 <= ((z00 == 9) >> 1); 1: r4 <= z01; 3: r4 <= ~r4; endcase
  reg [15:0] r5 = 61289;
  always @(posedge ck2) if (a) r5 <= ((r0 ? b : z00) & (b < 1'd1));
  reg [3:0] r6 = 8;
  always @(posedge clk or posedge ri) if (ri) r6 <= 4'd14; else case ({a, b}) 0: r6 <= ((z00 | a) & {e, o00}); 1: r6 <= d; 3: r6 <= ~r6; endcase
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
  assign y_r6 = r6;
endmodule
