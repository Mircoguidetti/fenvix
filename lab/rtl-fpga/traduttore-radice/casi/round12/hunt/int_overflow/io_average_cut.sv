module io_average_cut(input clk, input we, input a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = m[0] + ((m[1] - m[0]) >> 1);
endmodule
