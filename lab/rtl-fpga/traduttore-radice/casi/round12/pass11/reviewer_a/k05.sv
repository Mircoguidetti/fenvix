module k05 #(parameter N=32, W=32)(input clk, input [W-1:0] d, input [4:0] k, input push, pop, input [W-1:0] flush, output logic [W-1:0] o);
 logic [W-1:0] e [N]; logic [N-1:0] vld;
 always_ff @(posedge clk) begin
  for (int i=0;i<N-1;i++) if (pop) begin for (int b=0;b<W;b++) if (!flush[b]) e[i][b] <= e[i+1][b]; vld[i] <= vld[i+1]; end
  if (push) begin e[k] <= d; vld[k] <= 1; end
 end
 assign o = vld[0] ? e[0] : '0;
endmodule
