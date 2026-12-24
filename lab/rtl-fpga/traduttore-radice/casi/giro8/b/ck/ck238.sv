module ck238_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 0; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck238_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 0;
  always @(negedge ck or negedge r) if (!r) o <= 5; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck238(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [15:0] y_r0, output [0:0] y_r1, output [0:0] y_r2, output [3:0] y_r3, output [3:0] y_r4, output [7:0] y_mq);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck238_c0 u00 (.ck(clk), .r(rst), .en(a), .x(((6 >> 1) >> 1)), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck238_c0 u01 (.ck(ck2), .r(rst), .en(b), .x(4'd0), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck238_c1 #(3) u10 (.ck(clk), .r(rst), .en(1'b1), .x((e | o01)), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck238_c1 u11 (.ck(clk), .r(rst), .en(a), .x(o01), .o(o11), .z(z11));
  reg [15:0] r0 = 31018;
  always @(negedge clk) if (rst & 1'b1) r0 <= 16'd56596; else r0 <= {d, b};
  reg [0:0] r1;
  always @(posedge rst, posedge ck2) if (rst & 1'b1) r1 <= 1'd0; else if (b) r1 <= {o01, r0};
  reg [0:0] r2;
  always @(negedge rst_n or posedge clk) if (rst_n == 1'b0) r2 <= 1'd0; else r2 <= (z10 | {z00, z00});
  reg [3:0] r3;
  always @(posedge clk) if (rst) r3 <= 4'd5; else case (c[1:0]) 0: r3 <= z00; 1: r3 <= e; 3: r3 <= ~r3; endcase
  reg [3:0] r4;
  always @(posedge rst or posedge ck2) if (rst) r4 <= 4'd10; else case (c[1:0]) 0: r4 <= (1 | 6); 1: r4 <= {z10, o11}; 3: r4 <= ~r4; endcase
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= o10; always @(posedge clk) mq <= m[c[3:2]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_o10 = o10;
  assign y_z10 = z10;
  assign y_o11 = o11;
  assign y_z11 = z11;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_mq = mq;
endmodule
