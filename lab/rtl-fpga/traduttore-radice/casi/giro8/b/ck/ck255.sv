module ck255_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or posedge r) if (r) o <= 191; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck255(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [15:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [15:0] y_r3, output [0:0] y_r4, output [15:0] y_r5, output [7:0] y_mq);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire rj; assign rj = ~rst;
  wire [7:0] o00, z00; ck255_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(b), .x(((d - c) ^ (c - b))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck255_c0 u01 (.ck(clk), .r(rst), .en(1'b1), .x(({a, b} < (1 & z00))), .o(o01), .z(z01));
  reg [15:0] r0;
  always @(posedge ck2) r0 <= (~(8'd84) < 1);
  reg [3:0] r1;
  always @(posedge clk, negedge rst_n) if (!rst_n || 1'b0) r1 <= 4'd13; else case ({a, b}) 0: r1 <= z01; 1: r1 <= ((o01 + 1'd1) - (o00 >> 1)); 3: r1 <= ~r1; endcase
  reg [4:0] r2 = 5;
  always @(negedge clk, negedge rj) if (~rj) r2 <= 5'd31; else if (a) r2 <= o01;
  reg [15:0] r3 = 21936;
  always @(negedge rj, negedge ck2) if (!rj) r3 <= 16'd12111; else begin if (a) r3 <= a; else if (b) r3 <= r3 + 1; end
  reg [0:0] r4;
  always @(negedge ck2) if (~rj) r4 <= 1'd0; else if (a) r4 <= (c == ~(a));
  reg [15:0] r5 = 10638;
  always @(negedge clk) if (!rst_n) r5 <= 16'd11820; else case ({a, b}) 0: r5 <= (o01 - e); 1: r5 <= ((d < r2) < r0); 3: r5 <= ~r5; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (e ? (r2 >> 1) : z01); always @(posedge ck2) mq <= m[c[3:2]];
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
endmodule
