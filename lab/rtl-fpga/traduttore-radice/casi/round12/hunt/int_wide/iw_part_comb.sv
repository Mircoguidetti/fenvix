module iw_part_comb(input clk, input we, input [1:0] a, input [7:0] d, input [95:0] k, output logic [95:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin q = k; q[40 +: 32] = 32'(m[0]) - 32'(m[1]); end
endmodule
