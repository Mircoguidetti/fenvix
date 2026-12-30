module sorter(input clk, rst_n, input v, input [6-1:0][11:0] d, output logic [6-1:0][11:0] q, output logic qv);
logic [11:0] st [0:6][0:6-1]; logic [6:0] vv;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) vv <= 0; else begin vv <= {vv[6-1:0], v}; for (int s=0;s<6;s++) for (int i=0;i<6;i++) begin if (s==0) st[0][i] <= d[i]; if ((i^s)&1) begin if (i+1<6) begin if (st[s][i] > st[s][i+1]) begin st[s+1][i] <= st[s][i+1]; st[s+1][i+1] <= st[s][i]; end else begin st[s+1][i] <= st[s][i]; st[s+1][i+1] <= st[s][i+1]; end end else st[s+1][i] <= st[s][i]; end else if (i==0) st[s+1][i] <= st[s][i]; end end
always_comb for (int i=0;i<6;i++) q[i] = st[6][i];
assign qv = vv[6];
endmodule
