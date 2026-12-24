module ck119_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 4;
  always @(posedge ck or posedge r) if (r) o <= 7; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck119(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [7:0] y_r1, output [7:0] y_r2, output [0:0] y_r3, output [4:0] y_r4, output [4:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck119_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x({e, c}), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck119_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x((6 - ~o00)), .o(o01), .z(z01));
  reg [4:0] r0;
  always @(posedge ri, posedge clk) if (ri == 1) r0 <= 5'd11; else case ({a, b}) 0: r0 <= (c < (c & e)); 1: r0 <= (~6 ? o00 : e); 3: r0 <= ~r0; endcase
  reg [7:0] r1 = 129;
  always @(negedge rst_n, negedge clk) if (~rst_n) r1 <= 8'd98; else case (c[1:0]) 0: r1 <= ((z01 & z01) & (o01 == e)); 1: r1 <= ~(r0 ^ c); 3: r1 <= ~r1; endcase
  reg [7:0] r2 = 11;
  always @(posedge clk) case ({a, b}) 0: r2 <= {r0, o01}; 1: r2 <= ((d >> 1) ^ r1); 3: r2 <= ~r2; endcase
  reg [0:0] r3 = 1;
  always @(negedge rj or negedge ck2) if (!rj) r3 <= 1'd0; else if (b) r3 <= 0;
  reg [4:0] r4;
  always @(posedge ck2, negedge rst_n) if (~rst_n) r4 <= 5'd28; else if (a) r4 <= r1;
  reg [4:0] r5;
  always @(posedge ck2 or posedge rst) if (rst & 1'b1) r5 <= 5'd16; else r5 <= {c, b};
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= o01; always @(negedge ck2) mq <= m[c[3:2]];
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
  assign y_r5 = r5;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
