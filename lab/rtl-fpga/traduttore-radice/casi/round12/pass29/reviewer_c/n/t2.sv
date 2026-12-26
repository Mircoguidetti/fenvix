module t2 #(parameter int N=8)(input clk, input [N-1:0] a, output logic [N-1:0] y);
 function automatic int idx(int i, int j); idx = (i*(i+1))/2 + j; endfunction
 wire [N*(N+1)/2-1:0] w;
 for (genvar i=0;i<N;i++) begin : R
  for (genvar j=0;j<=i;j++) begin : C
   assign w[(i*(i+1))/2 + j] = a[i] & a[j];
  end
  always_ff @(posedge clk) y[i] <= ^w[idx(i,0) +: i+1];
 end
endmodule
