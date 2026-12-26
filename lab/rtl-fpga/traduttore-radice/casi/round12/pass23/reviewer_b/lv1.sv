module lv1(input clk, input [7:0] a, b, input [2:0] i, output logic [7:0] v, output logic [2:0] k, output logic [7:0] v2, output logic [2:0] k2);
  always_comb begin v = a; k = i; {k, v[k]} = b[3:0]; end      // target chosen with the old k
  always_ff @(posedge clk) begin {k2, v2[k2]} = b[3:0]; end
endmodule
