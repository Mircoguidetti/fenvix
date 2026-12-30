module t(input clk,rst,input v,input [15:0] pc,input [1:0] cv,input [1:0][9:0] ci,input [1:0][31:0] cd,input rd,output logic [31:0] o,output logic ov);
typedef struct packed {logic valid; logic done; logic [15:0] pc; logic [31:0] res;} e_t; e_t [255:0] q; logic [9:0] h,t_;
always_ff @(posedge clk) if(rst) begin h<=0; t_<=0; for(int i=0;i<256;i++) begin q[i].valid<=0; q[i].done<=0; end end else begin for(int i=0;i<256;i++) begin for(int c=0;c<2;c++) if(cv[c]&&ci[c]==i) begin q[i].done<=1; q[i].res<=cd[c]; end if(v&&t_==i) begin q[i].valid<=1; q[i].done<=0; q[i].pc<=pc; end if(rd&&h==i) q[i].valid<=0; end if(v) t_<=t_==255?0:t_+1; if(rd) h<=h==255?0:h+1; end
assign o=q[h%256].res; assign ov=q[h%256].valid&q[h%256].done; endmodule
