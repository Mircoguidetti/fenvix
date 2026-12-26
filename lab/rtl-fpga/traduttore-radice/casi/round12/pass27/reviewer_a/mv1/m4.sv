module m4(input clk, input [7:0] a, b, output logic [7:0] o);
  always_ff @(posedge clk) begin logic [3:0] t; t = 9; t = t + 1; o <= a + b[t]; end
endmodule
