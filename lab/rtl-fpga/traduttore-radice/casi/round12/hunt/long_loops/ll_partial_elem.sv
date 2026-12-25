module ll_partial_elem(input clk, input [99:0] x, input [7:0] d, input [6:0] a, output logic [7:0] q);
  logic [7:0] m [0:99];
  always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin if (x[i]) m[i][3:0] <= d[3:0]; else m[i][7:5] <= d[7:5] ^ m[99 - i][2:0]; end q <= a < 100 ? m[a] : 0; end
endmodule
