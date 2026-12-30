module n2 #(parameter N = 4) (input logic clk, rst_n, en, input logic [N-1:0][7:0] a, output logic [N-1:0][7:0] o);
  logic [7:0] vp [N]; logic [7:0] sa [N][N+1];
  always_ff @(posedge clk) 
    for (int i = 0; i < N; i++)
      if (en) sa[i][i+1] <= sa[i][i];
  for (genvar i = 0; i < N; i++) begin assign sa[i][0] = a[i]; 
    assign o[i] = sa[i][N]; end
endmodule
