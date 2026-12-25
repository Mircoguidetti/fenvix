module u1(input clk, input [31:0] a, b, input [4:0] s, input [7:0] p [2], input [0:0] i, output logic [31:0] z, output logic [7:0] y);
  always_ff @(posedge clk) z <= (~{31'd0, a != b}) >> s;
  always_ff @(posedge clk) y <= p[i] / p[i];
endmodule
