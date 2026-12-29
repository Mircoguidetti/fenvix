module t(input clk, input [15:0] a, input [2:0] n, input [7:0] d, output [7:0] y);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) m[$signed(a[n +: 3])] <= d;
  assign y = m[a[1:0]];
endmodule
