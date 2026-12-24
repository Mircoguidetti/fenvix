module ck220_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 126;
  always @(posedge ck or negedge r) if (!r) o <= 111; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck220(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [0:0] y_r1, output [7:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n == 0;
  wire [7:0] o00, z00; ck220_c0 u00 (.ck(clk), .r(rst_n), .en(b), .x(b), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck220_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x(b), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(posedge ri or posedge clk) if (ri) r0 <= 1'd0; else case (c[1:0]) 0: r0 <= ((b & z00) + (e | 9)); 1: r0 <= (a == (c - a)); 3: r0 <= ~r0; endcase
  reg [0:0] r1;
  always @(negedge rst_n, posedge clk) if (rst_n == 0) r1 <= 1'd0; else r1 <= ((z01 - r1) ? (o00 ? o01 : d) : (r1 ^ a));
  reg [7:0] r2;
  always @(posedge ck2, negedge rst_n) if (rst_n == 0) r2 <= 8'd224; else r2 <= o00;
  reg [7:0] r3 = 115;
  always @(posedge ri, negedge ck2) if (ri == 1) r3 <= 8'd73; else case ({a, b}) 0: r3 <= ((z00 + a) + 5); 1: r3 <= ((8'd130 - a) == z00); 3: r3 <= ~r3; endcase
  reg [3:0] r4;
  always @(posedge clk) if (!rst_n || 1'b0) r4 <= 4'd10; else case (c[1:0]) 0: r4 <= o01; 1: r4 <= ({d, e} ? {d, b} : (a ^ o01)); 3: r4 <= ~r4; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= r0; always @(negedge clk) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
