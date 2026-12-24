module ck248_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 34; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck248(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [3:0] y_r0, output [7:0] y_r1, output [15:0] y_r2, output [7:0] y_r3, output [7:0] y_mq);
  wire ri = rst_n == 0;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck248_c0 #(3) u00 (.ck(clk), .r(rst), .en(1'b1), .x(a), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck248_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x(((a + a) - (1 + d))), .o(o01), .z(z01));
  reg [3:0] r0;
  always @(posedge clk) if (!rst_n) r0 <= 4'd0; else if (b) r0 <= (d | (r0 ^ z00));
  reg [7:0] r1;
  always @(posedge clk) if (a) r1 <= ((a ? 3 : 1'd1) + (0 < z01));
  reg [15:0] r2;
  always @(posedge clk) if (!rj) r2 <= 16'd65523; else begin if (a) r2 <= ((a - a) & (o00 + c)); else if (b) r2 <= r2 + 1; end
  reg [7:0] r3;
  always @(negedge ck2) if (rst & 1'b1) r3 <= 8'd68; else case (c[1:0]) 0: r3 <= o01; 1: r3 <= (o01 + (r0 >> 1)); 3: r3 <= ~r3; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= o01; always @(negedge ck2) mq <= m[c[3:2]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_mq = mq;
endmodule
