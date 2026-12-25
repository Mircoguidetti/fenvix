module u0(input clk, input [31:0] a, b, input [4:0] s, output logic [31:0] z);
  always_ff @(posedge clk) z <= (~{31'd0, a != b}) >> s;
endmodule
