module rf_array_whole(input clk, input [7:0] a, input c, output logic [7:0] q, output logic e);
  logic [7:0] m [0:2], n [0:2], z [2:0];
  always_ff @(posedge clk) begin m <= '{a, m[0], m[1]}; if (c) n <= m; else n <= '{default: 8'h11}; z = n; end
  assign q = z[0] ^ z[2]; assign e = m == n;
endmodule
