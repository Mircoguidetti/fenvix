module k03 #(parameter N=1024)(input clk, input [9:0] wa, ra, input d, we, input [N-1:0] m, output logic q, output logic [10:0] cnt, output logic [N-1:0] v);
 always_ff @(posedge clk) begin
  for (int i=0;i<N;i++) begin if (we && wa==i) v[i] <= d; else if (m[i]) v[i] <= v[(i+1)%N]; end
  q <= v[ra]; cnt <= '0; end
endmodule
