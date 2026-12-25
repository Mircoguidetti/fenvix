module s3 #(parameter N=16, W=32)(input clk, rst_n, input [N-1:0] v, input [N-1:0][3:0] dst, input [N-1:0][W-1:0] d, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] od, output logic [N-1:0] rdy);
 logic [N-1:0][N-1:0] rq, gn; logic [N-1:0][3:0] ptr;
 for (genvar o=0;o<N;o++) begin : g
  logic [N-1:0] g1; logic f;
  for (genvar i=0;i<N;i++) assign rq[o][i] = v[i] & dst[i] == o;
  always_comb begin g1 = 0; f = 0; for (int k=0;k<N;k++) if (!f && rq[o][(ptr[o]+k)%N]) begin g1[(ptr[o]+k)%N] = 1; f = 1; end end
  assign gn[o] = g1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr[o] <= 0; ov[o] <= 0; end else begin ov[o] <= |g1; if (|g1) for (int i=0;i<N;i++) if (g1[i]) begin ptr[o] <= i+1; od[o] <= d[i]; end end
 end
 always_comb for (int i=0;i<N;i++) begin rdy[i] = 0; for (int o=0;o<N;o++) rdy[i] |= gn[o][i]; end
endmodule
