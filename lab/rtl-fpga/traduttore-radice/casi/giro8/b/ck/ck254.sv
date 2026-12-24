module ck254_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 6;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck254(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [4:0] y_r1, output [0:0] y_r2, output [0:0] y_r3, output [4:0] y_r4, output [7:0] y_r5, output [4:0] y_r6);
  wire ri = rst_n == 0;
  wire [2:0] o00, z00; ck254_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(a), .x({a, c}), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck254_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(b), .x((z00 ? e : ~(b))), .o(o01), .z(z01));
  reg [4:0] r0 = 1;
  always @(posedge clk or posedge ri) if (ri == 1) r0 <= 5'd17; else begin if (a) r0 <= d; else if (b) r0 <= r0 + 1; end
  reg [4:0] r1;
  always @(posedge clk) if (~rst_n) r1 <= 5'd24; else case (c[1:0]) 0: r1 <= (1'd1 == (d >> 1)); 1: r1 <= ~(o01); 3: r1 <= ~r1; endcase
  reg [0:0] r2;
  always @(posedge clk) r2 <= (1 - ~(z01));
  reg [0:0] r3;
  always @(negedge clk, posedge rst) if (rst != 0) r3 <= 1'd1; else if (a) r3 <= o01;
  reg [4:0] r4;
  always @(posedge ck2 or negedge rst_n) if (rst_n == 0) r4 <= 5'd20; else case ({a, b}) 0: r4 <= {o00, z00}; 1: r4 <= (r3 ? r1 : z00); 3: r4 <= ~r4; endcase
  reg [7:0] r5;
  always @(posedge clk, posedge rst) if (rst & 1'b1) r5 <= 8'd19; else if (b) r5 <= (c < o00);
  reg [4:0] r6;
  always @(posedge rst or posedge clk) if (rst & 1'b1) r6 <= 5'd13; else case (c[1:0]) 0: r6 <= (c & (z01 & r4)); 1: r6 <= (r5 + ~(r2)); 3: r6 <= ~r6; endcase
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
