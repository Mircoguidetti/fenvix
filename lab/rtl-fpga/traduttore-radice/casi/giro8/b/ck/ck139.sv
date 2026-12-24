module ck139_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck139(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [3:0] y_r1, output [7:0] y_r2, output [15:0] y_r3, output [15:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck139_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(1'b1), .x((4'd13 & d)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck139_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(b), .x(~(d ? 1 : 6)), .o(o01), .z(z01));
  reg [4:0] r0;
  always @(posedge clk) if (rst) r0 <= 5'd23; else r0 <= a;
  reg [3:0] r1;
  always @(negedge ck2, negedge rst_n) begin case (c[1:0]) 0: r1 <= a; 1: r1 <= (a + (9 == c)); 3: r1 <= ~r1; endcase if (!rst_n || 1'b0) r1 <= 4'd1; end
  reg [7:0] r2 = 184;
  always @(posedge clk or posedge ri) begin if (a) r2 <= (z00 >> 1); if (ri == 1) r2 <= 8'd224; end
  reg [15:0] r3;
  always @(negedge clk or negedge rst_n) if (~rst_n) r3 <= 16'd57183; else begin if (a) r3 <= ((r1 < z00) == (e == r0)); else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  always @(negedge rj, posedge clk) if (!rj) r4 <= 16'd24397; else case (c[1:0]) 0: r4 <= (~r2 + 4'd0); 1: r4 <= (r3 ^ (e == o01)); 3: r4 <= ~r4; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= b; always @(posedge ck2) mq <= m[c[3:2]];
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
