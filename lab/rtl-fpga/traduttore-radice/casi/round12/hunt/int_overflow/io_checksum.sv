module io_checksum(input clk, input we, input [2:0] a, input [15:0] d, output logic [15:0] q);
  logic [15:0] m [0:7]; logic [31:0] t; always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin t = 0; for (int i = 0; i < 8; i++) t = t + m[i]; t = (t >> 16) + (t & 32'hffff); q = ~t[15:0]; end
endmodule
