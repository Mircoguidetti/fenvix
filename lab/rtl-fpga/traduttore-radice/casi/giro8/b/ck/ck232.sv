module ck232_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(posedge ck or posedge r) if (r) o <= 3; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck232(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_r0, output [15:0] y_r1, output [0:0] y_r2, output [0:0] y_r3, output [7:0] y_r4, output [0:0] y_r5);
  wire ri = ~rst_n;
  wire [2:0] o00, z00; ck232_c0 u00 (.ck(ck2), .r(rst_n), .en(a), .x(~((b + 4))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck232_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x({b, z00}), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(posedge ck2) if (ri == 1) r0 <= 8'd68; else if (b) r0 <= ((r0 ^ z00) < (z01 | e));
  reg [15:0] r1;
  always @(negedge ck2) if (a) r1 <= e;
  reg [0:0] r2;
  initial r2 = 0;
  always @(posedge clk) if (ri == 1) r2 <= 1'd0; else if (b) r2 <= ((1 - b) == (o00 - r0));
  reg [0:0] r3 = 1;
  always @(negedge clk) r3 <= d;
  reg [7:0] r4 = 11;
  always @(negedge ck2) begin if (a) r4 <= a; else if (b) r4 <= r4 + 1; end
  reg [0:0] r5;
  always @(posedge clk) if (!rst_n || 1'b0) r5 <= 1'd1; else case (c[1:0]) 0: r5 <= {d, e}; 1: r5 <= z00; 3: r5 <= ~r5; endcase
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
