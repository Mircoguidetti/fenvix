module cfgreg(input logic clk,rst_n, input logic psel,pen,pwr, input logic [7:0] pa, input logic [31:0] pwd, input logic [3:0] pstrb, output logic [31:0] prd, output logic prdy,perr, input logic [7:0] irq_i, output logic irq);
 typedef enum logic [1:0] {IDLE,RUN,DONE,ERR} st_e; typedef struct packed {logic [15:0] len; logic [7:0] stride; logic [5:0] rsv; st_e st;} ctl_t; typedef union packed {ctl_t f; logic [31:0] r; logic [3:0][7:0] b;} u_t;
 u_t ctl[4]; logic [7:0] pend,en; 
 for (genvar i=0;i<4;i++) always_ff @(posedge clk or negedge rst_n) if(!rst_n) ctl[i].r<=32'(i*17); else if (psel&&pen&&pwr&&pa[7:4]==4'd1&&pa[3:2]==i) begin for (int b=0;b<4;b++) if (pstrb[b]) ctl[i].b[b]<=pwd[b*8+:8]; end else if (ctl[i].f.st==RUN) begin ctl[i].f.len<=ctl[i].f.len-1; if (ctl[i].f.len==1) ctl[i].f.st<=DONE; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin pend<='0; en<='0; end else begin pend <= (pend | irq_i) & ~((psel&pen&pwr&&pa==8'h20&&pstrb[0])?pwd[7:0]:8'h0); if (psel&pen&pwr&&pa==8'h24) en<=pwd[7:0]; end
 always_comb begin prdy=1; perr=0; prd='0; unique casez (pa) 8'b0001_????: prd=ctl[pa[3:2]].r; 8'h20: prd=32'(pend); 8'h24: prd=32'(en); default: perr=psel&pen; endcase end
 assign irq=|(pend&en);
endmodule
