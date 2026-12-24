module ck30_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 5;
  always @(negedge ck or posedge r) if (r) o <= 1; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck30(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [0:0] y_r0, output [0:0] y_r1, output [15:0] y_r2, output [0:0] y_r3, output [3:0] y_r4, output [3:0] y_r5, output [4:0] y_r6);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [2:0] o00, z00; ck30_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x(((c - 8'd220) ? (d ^ a) : c)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck30_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(1'b1), .x(((z00 & a) >> 1)), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(negedge clk or negedge rst_n) if (~rst_n) r0 <= 1'd0; else case ({a, b}) 0: r0 <= e; 1: r0 <= z01; 3: r0 <= ~r0; endcase
  reg [0:0] r1;
  always @(posedge clk, posedge rst) if (rst === 1'b1) r1 <= 1'd0; else if (a) r1 <= ((b - a) == (c + c));
  reg [15:0] r2;
  initial r2 = 14221;
  always @(posedge ck2) if (rst_n == 0) r2 <= 16'd52990; else if (b) r2 <= z01;
  reg [0:0] r3;
  initial r3 = 1;
  always @(negedge rst_n or posedge clk) if (!rst_n || 1'b0) r3 <= 1'd1; else if (a) r3 <= (d < r1);
  reg [3:0] r4;
  always @(posedge clk) if (rst & 1'b1) r4 <= 4'd1; else if (b) r4 <= (~a ^ (r0 >> 1));
  reg [3:0] r5;
  always @(posedge clk) begin if (a) r5 <= ((r3 ? 2 : z01) < (r0 - r1)); else if (b) r5 <= r5 + 1; end
  reg [4:0] r6;
  always @(posedge clk, posedge ri) if (ri) r6 <= 5'd6; else if (b) r6 <= 4'd5;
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
