module a9 #(parameter N=4)(input clk, we, input [3:0] wa, ra, input [N-1:0] be, input [N*8-1:0] d, output logic [N*8-1:0] q, input [$clog2(N)-1:0] rot);
 logic [N*8-1:0] m [16]; logic [N*8-1:0] r; logic [$clog2(N)-1:0] rr;
 always_ff @(posedge clk) begin for (int i=0;i<N;i++) if (we && be[i]) m[wa][8*i+:8] <= d[8*i+:8]; r<=m[ra]; rr<=rot; end
 always_comb for (int i=0;i<N;i++) q[8*i+:8] = r[8*((i+32'(rr))%N)+:8];
endmodule
