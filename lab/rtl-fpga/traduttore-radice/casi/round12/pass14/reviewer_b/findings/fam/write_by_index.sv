module t_write_by_index(input clk,input [7:0][15:0] d,input [7:0][$clog2(8)-1:0] s,input [7:0] v,output logic [7:0][15:0] q);
logic [7:0][15:0] x; always_comb begin x=q; for(int j=0;j<8;j++) if (v[j]) x[s[j]]=d[j]; end always_ff @(posedge clk) q<=x;
endmodule
