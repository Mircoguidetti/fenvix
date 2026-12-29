// time-multiplexed multi-context counters + performance counters + parity mem + write-first bram + registered output with enable + reset of memory output
module i3(input logic clk, rst, input logic [5:0] wa, ra, input logic we, re, input logic [71:0] d, input logic [8:0] bwe, output logic [71:0] q, output logic pe, output logic [15:0] ec);
 (* ram_style="block" *) logic [71:0] m [64]; logic [71:0] r; logic v; logic [5:0] rq; logic byp; logic [71:0] bd; logic [8:0] bb;
 always_ff @(posedge clk) begin if (re) r<=m[ra]; for (int i=0;i<9;i++) if (we && bwe[i]) m[wa][i*8+:8]<=d[i*8+:8]; end
 always_ff @(posedge clk) if (rst) begin v<=0; byp<=0; end else begin v<=re; byp<=we&&re&&wa==ra; bd<=d; bb<=bwe; end
 logic [71:0] mg; always_comb for (int i=0;i<9;i++) mg[i*8+:8]= byp&&bb[i]?bd[i*8+:8]:r[i*8+:8];
 always_ff @(posedge clk) if (rst) begin q<='0; ec<='0; pe<=0; end else if (v) begin q<=mg; pe<=^mg[71:64]!=^mg[63:0]; if (pe && ~&ec) ec<=ec+1; end endmodule
