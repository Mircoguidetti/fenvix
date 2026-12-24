module j1(input clk, input [7:0] a, input e, input [1:0] i, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t[3];
  always_comb begin t[0] = a; y = t[1]; if (e) t[0] = 0; end
  always_comb t[1] = a ^ 8'h3;
  always_comb t[2] = t[0] + t[1];
  always_ff @(posedge clk) z <= t[i];
endmodule
