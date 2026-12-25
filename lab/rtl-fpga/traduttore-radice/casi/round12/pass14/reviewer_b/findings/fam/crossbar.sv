module t_crossbar(input clk,input [7:0][31:0] d,input [7:0][$clog2(8)-1:0] s,input [7:0] v,output logic [7:0][31:0] q,output logic [7:0] qv);
always_ff @(posedge clk) begin qv<=0; for(int i=0;i<8;i++) for(int j=0;j<8;j++) if (v[j]&&s[j]==i) begin q[i]<=d[j]; qv[i]<=1; end end
endmodule
