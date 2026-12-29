module d02 #(parameter N=6)(input clk, rst, input [N-1:0] sel, input [N-1:0][15:0] d, input v, input [31:0] x, output logic [15:0] y, output logic [15:0] z, output logic err, output logic [N-1:0] rdy, input ro, output logic [15:0] qo);
 always_comb begin y='x; err=0; unique case (1'b1) sel[0]: y=d[0]; sel[1]: y=d[1]; sel[2]: y=d[2]; sel[3]: y=d[3]; sel[4]: y=d[4]; sel[5]: y=d[5]; default: begin y='0; err=1; end endcase end
 always_comb begin z='0; for (int i=0;i<N;i++) z |= {16{sel[i]}}&d[i]; end
 logic [N-1:0] vq; logic [N-1:0][15:0] dq; always_comb for (int i=N-1;i>=0;i--) rdy[i] = !vq[i] || (i==N-1 ? ro : rdy[i+1]);
 for (genvar i=0;i<N;i++) always_ff @(posedge clk or posedge rst) if (rst) vq[i]<=0; else if (rdy[i]) begin vq[i] <= i==0 ? v : vq[i-1]; dq[i] <= i==0 ? x[15:0]^x[31:16] : dq[i-1]; end assign qo=dq[N-1];
endmodule
