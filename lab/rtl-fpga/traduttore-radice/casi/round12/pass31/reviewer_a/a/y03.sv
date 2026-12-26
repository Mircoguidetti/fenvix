module s #(parameter int unsigned AW = 3)(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] m [(1 << AW) - 0]; always_ff @(posedge clk) m[a[2:0]] <= a; assign y = m[a[5:3]];
endmodule
module t(input clk, input [7:0] a, output logic [7:0] y, z);
  s u(clk, a, y); s #(4) v(clk, a, z);
endmodule
