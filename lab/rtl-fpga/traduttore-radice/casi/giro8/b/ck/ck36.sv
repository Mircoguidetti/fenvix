module ck36_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 247;
  always @(posedge ck or posedge r) if (r) o <= 201; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck36(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [7:0] y_r3, output [4:0] y_r4, output [0:0] y_r5, output [15:0] y_r6, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire rk = rst;
  wire [7:0] o00, z00; ck36_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x({e, c}), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck36_c0 u01 (.ck(ck2), .r(rst_n), .en(1'b1), .x(((b - z00) - (b + z00))), .o(o01), .z(z01));
  reg [0:0] r0;
  initial r0 = 1;
  always @(posedge clk) case (c[1:0]) 0: r0 <= ((b ^ d) >> 1); 1: r0 <= (d ? {e, c} : (a + a)); 3: r0 <= ~r0; endcase
  reg [4:0] r1;
  initial r1 = 18;
  always @(posedge ri, negedge clk) if (ri == 1) r1 <= 5'd29; else case (c[1:0]) 0: r1 <= e; 1: r1 <= (o00 & (d & d)); 3: r1 <= ~r1; endcase
  reg [3:0] r2;
  initial r2 = 15;
  always @(posedge clk or posedge rk) begin if (a) r2 <= o01; if (rk) r2 <= 4'd5; end
  reg [7:0] r3;
  initial r3 = 137;
  always @(negedge clk) if (b) r3 <= ((z01 >> 1) & r0);
  reg [4:0] r4;
  initial r4 = 5;
  always @(posedge clk, posedge rk) begin case (c[1:0]) 0: r4 <= ((d ^ z00) >> 1); 1: r4 <= d; 3: r4 <= ~r4; endcase if (rk) r4 <= 5'd23; end
  reg [0:0] r5 = 1;
  always @(posedge clk, posedge rst) if (rst) r5 <= 1'd1; else if (b) r5 <= {z01, r3};
  reg [15:0] r6;
  always @(negedge ck2) case (c[1:0]) 0: r6 <= (d < (r1 == b)); 1: r6 <= o00; 3: r6 <= ~r6; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= ((e & 1'd0) - (z00 | b)); always @(negedge clk) mq <= m[c[3:2]];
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
