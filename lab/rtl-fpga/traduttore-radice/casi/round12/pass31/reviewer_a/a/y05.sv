module s #(parameter N = 8, localparam L = $clog2(N))(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] m [1 << L]; always_ff @(posedge clk) m[a[2:0]] <= a; assign y = m[a[5:3]];
endmodule
module t(input clk, input [7:0] a, output logic [7:0] y, z);
  s u(clk, a, y); s #(4) v(clk, a, z);
endmodule
