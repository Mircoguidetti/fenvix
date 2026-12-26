module lru #(parameter WAYS=8, SETS=5)(input clk, input rst, input acc, input [2:0] set, input [2:0] way, output logic [2:0] vict); localparam L=$clog2(WAYS);
 logic [WAYS-2:0] t[SETS]; logic [WAYS-2:0] n; wire [2:0] s = set>=SETS ? 3'd0 : set;
 always_comb begin automatic int k; n=t[s]; k=0; for(int l=0;l<L;l++) begin n[k]=~way[L-1-l]; k=2*k+1+int'(way[L-1-l]); end end
 always_comb begin automatic int k; k=0; vict='0; for(int l=0;l<L;l++) begin vict[L-1-l]=t[s][k]; k=2*k+1+(t[s][k]?1:0); end end
 always_ff @(posedge clk) if(rst) t<='{default:'0}; else if(acc) t[s]<=n;
endmodule
