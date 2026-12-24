module ck102_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 88;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck102(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [4:0] y_r3, output [7:0] y_r4, output [0:0] y_r5, output [3:0] y_r6, output [7:0] y_mq);
  wire [7:0] o00, z00; ck102_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(a), .x(e), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck102_c0 u01 (.ck(ck2), .r(rst), .en(1'b1), .x(((2 < o00) == b)), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(negedge clk) begin if (a) r0 <= (z01 == b); else if (b) r0 <= r0 + 1; end
  reg [0:0] r1;
  always @(negedge ck2) if (a) r1 <= ({b, r1} < (o01 < z00));
  reg [0:0] r2;
  initial r2 = 0;
  always @(posedge clk, posedge rst) begin if (b) r2 <= ((a - z01) + z01); if (rst != 0) r2 <= 1'd0; end
  reg [4:0] r3 = 15;
  always @(posedge clk, posedge rst) if (rst != 0) r3 <= 5'd4; else begin if (a) r3 <= z01; else if (b) r3 <= r3 + 1; end
  reg [7:0] r4;
  always @(negedge rst_n, posedge clk) if (!rst_n) r4 <= 8'd248; else r4 <= ((r1 ^ e) - z01);
  reg [0:0] r5;
  always @(posedge rst or negedge clk) if (rst == 1'b1) r5 <= 1'd1; else begin if (a) r5 <= ~b; else if (b) r5 <= r5 + 1; end
  reg [3:0] r6;
  always @(negedge rst_n, posedge clk) if (rst_n == 1'b0) r6 <= 4'd4; else case ({a, b}) 0: r6 <= (r2 >> 1); 1: r6 <= ((o01 ^ o01) - (e & 1'd0)); 3: r6 <= ~r6; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= r2; always @(negedge ck2) mq <= m[c[3:2]];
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
