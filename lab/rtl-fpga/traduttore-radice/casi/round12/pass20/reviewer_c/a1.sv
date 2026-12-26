// known variants around the newest rules
module t_a1(input clk, input [7:0] a, output logic [7:0] o); // $past in a function-less loop with generate var
  always_ff @(posedge clk) for (int i=0;i<8;i++) o[i] <= $past(a[i]) ^ a[7-i]; endmodule
module t_a2(input clk, input [7:0] a, output logic [7:0] o);
  logic [7:0] m [4]; always_ff @(posedge clk) begin m[0]<=a; for (int i=1;i<4;i++) m[i]<=m[i-1]; end
  assign o = m.sum() with (item); endmodule
module t_a3(input clk, input [7:0] a, output logic [9:0] o);
  logic [7:0] m [4]; always_ff @(posedge clk) begin m[0]<=a; for (int i=1;i<4;i++) m[i]<=m[i-1]; end
  assign o = m.sum(); endmodule
module t_a4(input clk, input [7:0] a, output logic [9:0] o);
  logic [7:0] m [4]; always_ff @(posedge clk) begin m[0]<=a; for (int i=1;i<4;i++) m[i]<=m[i-1]; end
  assign o = 10'(m.xor()); endmodule
module t_a5(input clk, input [7:0] a, output logic o);
  logic [7:0] m [4]; always_ff @(posedge clk) begin m[0]<=a; for (int i=1;i<4;i++) m[i]<=m[i-1]; end
  always_comb o = m.sum() > 300; endmodule
module t_a6(input clk, input [7:0] a, output logic [7:0] o);
  bit b [8]; always_comb for (int i=0;i<8;i++) b[i]=a[i];
  always_ff @(posedge clk) o <= b.sum(); endmodule
module t_a7(input clk, input [7:0] a, output logic [7:0] o);
  always_ff @(posedge clk) o <= $countones(a) + $clog2(a) + $onehot(a) + $onehot0(a) + $isunknown(a); endmodule
module t_a8(input clk, input [7:0] a, output logic [15:0] o);
  typedef struct packed {logic [3:0] h; logic signed [3:0] l;} s; s x; assign x = a;
  always_ff @(posedge clk) o <= x.l + x.h + 16'sd3 * x.l; endmodule
module t_a9(input clk, input [7:0] a, output logic [15:0] o);
  logic signed [7:0] s; assign s = a; always_ff @(posedge clk) o <= {s >>> 1, s} + (s >>> 1); endmodule
module t_b1(input clk, input [7:0] a, output logic [15:0] o);
  logic [3:0][3:0] g; always_ff @(posedge clk) begin g[a[1:0]][a[3:2]] <= a[7]; g[a[5:4]] <= a[7:4]; end assign o = g; endmodule
