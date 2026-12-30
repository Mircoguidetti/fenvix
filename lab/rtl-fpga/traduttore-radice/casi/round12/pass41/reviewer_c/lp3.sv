module lp3 #(parameter N = 66) (input logic clk, input logic [3:0] d, input logic [N-1:0] a, output logic [N-1:0][3:0] c);
  always_ff @(posedge clk) for (int o = 0; o < N; o++) if (a[o]) c[o] <= o == 0 ? d : c[o == 0 ? 0 : o-1];
endmodule
