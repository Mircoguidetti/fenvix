module t_write_array_by_index(input clk,input [7:0][15:0] d,input [7:0][$clog2(8)-1:0] s,input [7:0] v,output logic [15:0] q);
logic [15:0] x[8],r[8]; always_comb begin x=r; for(int j=0;j<8;j++) if (v[j]) x[s[j]]=x[s[j]]+d[j]; end always_ff @(posedge clk) r<=x; assign q=r[s[0]];
endmodule
