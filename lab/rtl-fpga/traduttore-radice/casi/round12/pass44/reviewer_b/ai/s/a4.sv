module a4 #(parameter N=4)(input clk, rst, input [N*8-1:0] d, input [$clog2(N):0] nb, input vi, ro, output logic [N*8-1:0] q, output vo, output ri);
 // gear box: bytes put after those that wait
 logic [2*N*8-1:0] b, bn; logic [$clog2(N)+1:0] f, fn;
 assign vo = f >= N; assign ri = f <= N; assign q = b[N*8-1:0];
 always_comb begin bn=b; fn=f; if (vo && ro) begin bn = bn >> (N*8); fn = fn - N; end
  if (vi && ri) begin for (int i=0;i<N;i++) if (i < nb) bn[(32'(fn)+i)*8 +: 8] = d[i*8 +: 8]; fn = fn + nb; end end
 always_ff @(posedge clk) if (rst) begin b<='0; f<='0; end else begin b<=bn; f<=fn; end
endmodule
