module t_rob(input clk,rst,input [3:0] v,input [3:0][$clog2(16)-1:0] tag,input [3:0][31:0] d,input fl,input [1:0] pop,output logic [31:0] o,output logic full);
typedef struct packed {logic valid, done; logic [4:0] rd; logic [31:0] data;} e_t; e_t r [16]; logic [$clog2(16)-1:0] h, t;
always_ff @(posedge clk) if (rst) begin h<=0;t<=0; for (int i=0;i<16;i++) r[i]<='0; end else begin for (int k=0;k<4;k++) if (v[k]) for (int i=0;i<16;i++) if (tag[k]==i && r[i].valid) begin r[i].done<=1; r[i].data<=d[k]; end
 for (int k=0;k<2;k++) if (pop>k && r[h+k[0]].done) r[h+k[0]].valid<=0; h<=h+pop; if (!full) begin r[t].valid<=1; r[t].done<=0; r[t].rd<=d[0][4:0]; t<=t+1; end if (fl) for (int i=0;i<16;i++) r[i].valid<=0; end
assign full=r[t].valid; assign o=r[h].data ^ r[h].rd;
endmodule
