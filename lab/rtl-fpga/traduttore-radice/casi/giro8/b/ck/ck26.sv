module ck26_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 0;
  always @(posedge ck or posedge r) if (r) o <= 159; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck26(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [0:0] y_r1, output [3:0] y_r2, output [4:0] y_r3, output [3:0] y_r4, output [7:0] y_r5, output [15:0] y_r6, output [7:0] y_mq);
  wire ri = !rst_n;
  wire [7:0] o00, z00; ck26_c0 #(3) u00 (.ck(ck2), .r(rst), .en(a), .x(1'd0), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck26_c0 u01 (.ck(ck2), .r(rst), .en(1'b1), .x(((e ? 1'd0 : e) == (d & c))), .o(o01), .z(z01));
  reg [0:0] r0 = 1;
  always @(posedge rst or posedge clk) if (rst != 0) r0 <= 1'd1; else begin if (a) r0 <= c; else if (b) r0 <= r0 + 1; end
  reg [0:0] r1 = 1;
  always @(posedge clk or posedge ri) if (ri == 1) r1 <= 1'd0; else case ({a, b}) 0: r1 <= o00; 1: r1 <= (1'd0 ^ r0); 3: r1 <= ~r1; endcase
  reg [3:0] r2 = 6;
  always @(posedge ck2, posedge ri) if (ri == 1) r2 <= 4'd15; else case (c[1:0]) 0: r2 <= (1 & (d ^ o00)); 1: r2 <= ~(9 & r1); 3: r2 <= ~r2; endcase
  reg [4:0] r3 = 17;
  always @(posedge ck2) begin if (b) r3[2:0] <= ((1'd0 < b) < (b >> 1)); r3[4:3] <= ~(5 - a); end
  reg [3:0] r4;
  always @(posedge clk) if (b) r4[0:0] <= (4'd4 < r2);
  always @(negedge clk) if (b) r4[3:1] <= (8 >> 1);
  reg [7:0] r5;
  always @(negedge clk, negedge rst_n) if (!rst_n) r5 <= 8'd78; else if (b) r5 <= {d, z01};
  reg [15:0] r6;
  always @(posedge clk or posedge rst) if (rst != 0) r6 <= 16'd30245; else begin if (a) r6 <= (c < (z01 == b)); else if (b) r6 <= r6 + 1; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= ((7 < r3) < z00); always @(negedge clk) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
