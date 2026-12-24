module whole_literal(input clk, input rst_n, input s, input [1:0] a, input [7:0] d, input [7:0] e, output [7:0] y, output [7:0] z);
  logic [7:0] m [4], w [2][2];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default: 8'h5a}; else if (s) m <= '{d, e, d + e, 8'd9}; else m[a] <= d;
  always_comb w = '{'{d, e}, '{default: m[a]}};
  assign y = m[a], z = w[a[1]][a[0]];
endmodule
