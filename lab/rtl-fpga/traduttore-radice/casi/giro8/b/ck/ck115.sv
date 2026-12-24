module ck115_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or posedge r) if (r) o <= 4; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck115(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [15:0] y_r0, output [0:0] y_r1, output [15:0] y_r2, output [3:0] y_r3, output [7:0] y_r4, output [4:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = ~rst_n;
  wire [2:0] o00, z00; ck115_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x(~(b ^ c)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck115_c0 u01 (.ck(clk), .r(rst), .en(b), .x(b), .o(o01), .z(z01));
  reg [15:0] r0;
  initial r0 = 1278;
  always @(posedge clk) begin if (a) r0 <= {o00, o01}; else if (b) r0 <= r0 + 1; end
  reg [0:0] r1;
  initial r1 = 0;
  always @(posedge ck2, posedge ri) begin begin if (a) r1 <= ~(a ? c : c); else if (b) r1 <= r1 + 1; end if (ri == 1) r1 <= 1'd1; end
  reg [15:0] r2 = 15055;
  always @(posedge clk) begin if (b) r2[4:0] <= ((o01 ? a : r0) + (b == a)); if (a) r2[15:5] <= o01; end
  reg [3:0] r3;
  initial r3 = 2;
  always @(posedge clk) if (a) r3[2:0] <= r1;
  always @(posedge ck2) if (b) r3[3:3] <= {c, r1};
  reg [7:0] r4;
  initial r4 = 99;
  always @(posedge clk) case ({a, b}) 0: r4 <= (o01 >> 1); 1: r4 <= ((d < z00) | (o00 + o00)); 3: r4 <= ~r4; endcase
  reg [4:0] r5 = 26;
  always @(negedge ck2) if (a) r5 <= d;
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= r0; always @(posedge clk) mq <= m[c[3:2]];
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
