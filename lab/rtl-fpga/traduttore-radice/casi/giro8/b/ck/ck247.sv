module ck247_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck247(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [7:0] y_r0, output [3:0] y_r1, output [15:0] y_r2, output [15:0] y_r3, output [7:0] y_mq, output [7:0] y_ma);
  wire [2:0] o00, z00; ck247_c0 u00 (.ck(clk), .r(rst), .en(1'b1), .x(((d - b) & a)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck247_c0 #(3) u01 (.ck(ck2), .r(rst), .en(a), .x(((z00 < e) ^ (e - e))), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(posedge ck2) if (rst & 1'b1) r0 <= 8'd90; else r0 <= ((8'd147 & 4) == (r0 < o00));
  reg [3:0] r1 = 4;
  always @(posedge rst or posedge ck2) if (rst == 1'b1) r1 <= 4'd5; else if (b) r1 <= b;
  reg [15:0] r2;
  always @(negedge rst_n, posedge clk) if (!rst_n || 1'b0) r2 <= 16'd16941; else r2 <= c;
  reg [15:0] r3 = 63373;
  always @(posedge clk, posedge rst) if (rst == 1'b1) r3 <= 16'd56305; else case ({a, b}) 0: r3 <= (z01 ^ e); 1: r3 <= ((z00 < e) ? (z00 + o00) : (b ^ a)); 3: r3 <= ~r3; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= o01; always @(negedge clk) mq <= m[c[3:2]];
  wire [7:0] ma = m[d[1:0]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_mq = mq;
  assign y_ma = ma;
endmodule
