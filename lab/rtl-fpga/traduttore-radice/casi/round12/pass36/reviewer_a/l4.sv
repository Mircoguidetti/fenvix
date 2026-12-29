module l4(input logic clk, input logic [3:0] rq, input logic [2:0] pr [4], input logic hold, output logic [3:0] g, output logic [1:0] ix, output logic v, output logic [5:0] m);
 logic [3:0] n; always_comb begin n='0; ix='x; v=0; for (int p=7;p>=0;p--) if (!v) for (int i=0;i<4;i++) if (!v && rq[i] && pr[i]==p) begin n[i]=1; ix=i[1:0]; v=1; end end
 always_ff @(posedge clk) if (!hold) g<=n; always_comb priority if (g[0]) m=1; else if (g[1]) m=2; else if (|g[3:2]) m={g,2'b11}; else m='0; endmodule
