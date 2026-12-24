module ck18_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(negedge ck or negedge r) if (!r) o <= 7; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + I; assign z = t;
endmodule
module ck18(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_r0, output [15:0] y_r1, output [7:0] y_r2, output [4:0] y_r3, output [0:0] y_r4, output [4:0] y_r5, output [7:0] y_mq, output [7:0] y_ma);
  wire ri = rst_n ? 1'b0 : 1'b1;
  wire [2:0] o00, z00; ck18_c0 u00 (.ck(ck2), .r(rst_n), .en(a), .x(d), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck18_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(a), .o(o01), .z(z01));
  reg [7:0] r0 = 194;
  always @(posedge clk) case (c[1:0]) 0: r0 <= o01; 1: r0 <= (1'd1 >> 1); 3: r0 <= ~r0; endcase
  reg [15:0] r1;
  initial r1 = 15444;
  always @(posedge clk) begin if (a) r1[4:0] <= o01; r1[15:5] <= {z01, o01}; end
  reg [7:0] r2;
  always @(posedge clk, negedge rst_n) if (!rst_n) r2 <= 8'd158; else if (b) r2 <= ({z00, r1} & r1);
  reg [4:0] r3 = 8;
  always @(posedge ck2) if (rst != 0) r3 <= 5'd30; else r3 <= (d | (a ^ 1'd0));
  reg [0:0] r4;
  always @(negedge ck2) if (!rst_n || 1'b0) r4 <= 1'd0; else case ({a, b}) 0: r4 <= o00; 1: r4 <= r1; 3: r4 <= ~r4; endcase
  reg [4:0] r5;
  always @(negedge ck2) r5 <= ((r3 ? d : e) < ~r3);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (o00 < (o00 == d)); always @(posedge clk) mq <= m[c[3:2]];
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
