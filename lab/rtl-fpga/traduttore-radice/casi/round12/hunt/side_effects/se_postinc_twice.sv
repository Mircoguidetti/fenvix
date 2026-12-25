module se_postinc_twice(input clk, input [7:0] d, output logic [7:0] q, r);
  int i;
  always_ff @(posedge clk) begin i = d; q <= i++ + i++; r <= i; end
endmodule
