module c7(input clk, input [2:0] s, input [3:0] a, output logic [15:0] o, output logic [7:0] y);
  always_comb begin o = '0; o[s[1:0]*4 +: 4] = a; end
  always_ff @(posedge clk) y[s] <= a[0];
endmodule
