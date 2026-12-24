module ck118_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 1; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck118(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [0:0] y_r0, output [4:0] y_r1, output [0:0] y_r2, output [3:0] y_r3, output [3:0] y_r4, output [7:0] y_mq, output [7:0] y_ma);
  wire [2:0] o00, z00; ck118_c0 u00 (.ck(clk), .r(rst_n), .en(1'b1), .x(8'd152), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck118_c0 u01 (.ck(ck2), .r(rst_n), .en(b), .x(((c ? a : o00) | (o00 == c))), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(negedge clk) if (b) r0 <= {o00, z01};
  reg [4:0] r1 = 18;
  always @(posedge clk) case ({a, b}) 0: r1 <= ((e & c) & (r0 + d)); 1: r1 <= a; 3: r1 <= ~r1; endcase
  reg [0:0] r2;
  initial r2 = 1;
  always @(negedge clk or posedge rst) if (rst) r2 <= 1'd0; else begin if (a) r2 <= (9 ? (z01 + o00) : (o01 >> 1)); else if (b) r2 <= r2 + 1; end
  reg [3:0] r3;
  always @(posedge ck2) r3 <= r2;
  reg [3:0] r4;
  always @(negedge clk or posedge rst) begin begin if (a) r4 <= ((c ? d : r2) ^ (7 >> 1)); else if (b) r4 <= r4 + 1; end if (rst == 1'b1) r4 <= 4'd7; end
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge clk) if (a) m[c[1:0]] <= z01; always @(posedge ck2) mq <= m[c[3:2]];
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
