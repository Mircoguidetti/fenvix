module p01 #(parameter N=24, W=8)(input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [W-1:0] med);
 logic [W-1:0] a [N]; logic [W-1:0] t; logic sw;
 always_comb begin for (int i=0;i<N;i++) a[i] = d[i]; t = 0;
  for (int i=0;i<N;i++) begin sw = 0; for (int j=0;j<N-1-i;j++) if (a[j] > a[j+1]) begin t = a[j]; a[j] = a[j+1]; a[j+1] = t; sw = 1; end if (!sw) break; end
 end
 always_ff @(posedge clk) begin for (int i=0;i<N;i++) q[i] <= a[i]; med <= a[N/2]; end
endmodule
