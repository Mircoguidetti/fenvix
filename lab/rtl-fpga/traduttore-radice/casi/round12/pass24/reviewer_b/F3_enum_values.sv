// The value of a name of an `enum`, made from a parameter wider than the `enum`, or from a narrower one with a sign
module t1(input [7:0] a, output [7:0] y, output bad);
  localparam logic [15:0] BASE = 16'h4120;
  typedef enum logic [7:0] {LOW = 8'd1, PAGE = BASE >> 8} e; e x;       // 8'h41
  assign x = PAGE; assign y = x ^ a; assign bad = y != (8'h41 ^ a); endmodule
module t2(input [7:0] a, output [7:0] y, output bad);
  localparam logic [15:0] BASE = 16'h4120;
  typedef enum logic [7:0] {LOW = 8'd1, PAGE = BASE / 256} e; e x;       // 8'h41
  assign x = PAGE; assign y = x ^ a; assign bad = y != (8'h41 ^ a); endmodule
module t3(input [7:0] a, output [15:0] y, output bad);
  localparam logic signed [7:0] MIN = -8'sd3;
  typedef enum logic signed [15:0] {ZERO = 16'd0, LOW = MIN} e; e x;     // -3
  assign x = LOW; assign y = x ^ a; assign bad = y != (16'hfffd ^ a); endmodule
module t4(input [7:0] a, output [7:0] y, output bad);
  localparam logic [31:0] ADDR = 32'h4000_1200;
  typedef enum logic [3:0] {S0, S1 = ADDR[15:8] % 7} e; e x;             // 18 % 7 = 4
  assign x = S1; assign y = x ^ a; assign bad = y != (8'd4 ^ a); endmodule
module t5(input [7:0] a, output [7:0] y, output bad);
  localparam int FREQ = 100000;
  typedef enum logic [3:0] {S0, S1 = FREQ / 10000} e; e x;               // 10
  assign x = S1; assign y = x ^ a; assign bad = y != (8'd10 ^ a); endmodule
module t6(input [7:0] a, output [7:0] y, output bad);
  typedef enum logic [1:0] {S0, S1 = (8'd200 > 8'd100), S2 = 3} e; e x;
  assign x = S1; assign y = x ^ a; assign bad = y != (8'd1 ^ a); endmodule
module t7(input [7:0] a, output [7:0] y, output bad);
  localparam FREQ = 100000; typedef enum logic [3:0] {S0, S1 = FREQ / 10000} e; e x;               // 10
  assign x = S1; assign y = x ^ a; assign bad = y != (8'd10 ^ a); endmodule
module t8(input [7:0] a, output [15:0] y, output bad);
  localparam logic signed [7:0] MIN = -8'sd3; typedef enum logic [15:0] {ZERO = 16'd0, LOW = MIN} e; e x;     // the sign goes on: 16'hfffd
  assign x = LOW; assign y = x ^ a; assign bad = y != (16'hfffd ^ a); endmodule
package cfg; localparam int unsigned CLK_HZ = 50_000_000, BAUD = 5_000_000; typedef enum logic [3:0] {IDLE = 0, BIT = CLK_HZ / BAUD - 1} cnt_e; endpackage
module t9(input clk, input rst, output logic tick, output bad); import cfg::*;       // a divider by 10
  logic [3:0] c; always_ff @(posedge clk) if (rst) c <= IDLE; else c <= c == BIT ? 0 : c + 1; assign tick = c == BIT;
  logic [3:0] d; always_ff @(posedge clk) if (rst) d <= 0; else d <= d == 9 ? 0 : d + 1; assign bad = tick != (d == 9); endmodule
