// t - clk=2
module t(input clk, rst, input acc, input [2:0] way, input [1:0] set, output logic [2:0] vic, output logic [6:0] tree_o);
 logic [6:0] tr[4]; function automatic logic [6:0] upd(logic [6:0] o, logic [2:0] w); int unsigned n=0; upd=o; for(int l=2;l>=0;l--) begin upd[n]=~w[l]; n=2*n+1+w[l]; end endfunction
 function automatic logic [2:0] find(logic [6:0] o); int unsigned n=0; for(int l=2;l>=0;l--) begin find[l]=o[n]; n=2*n+1+32'(o[n]); end endfunction
 always_ff @(posedge clk) if(rst) for(int i=0;i<4;i++) tr[i]<='0; else if(acc) tr[set]<=upd(tr[set],way); assign vic=find(tr[set]), tree_o=tr[set];
endmodule
