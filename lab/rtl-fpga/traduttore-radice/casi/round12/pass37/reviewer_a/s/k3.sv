module k3 #(parameter int N=8,W=16)(input logic clk, rst, input logic start, input logic signed [W-1:0] x, output logic signed [2*W+3:0] acc, output logic done, output logic [2:0] cnt);
 // vettore di MAC con ingresso a finestre, stato e saturazione
 typedef enum {IDLE,LOAD,RUN,FLUSH} st_t; st_t st; logic signed [W-1:0] win[N]; logic signed [2*W-1:0] pr[N]; logic signed [2*W+3:0] su; logic [N-1:0] vld;
 function automatic logic signed [W-1:0] coef(int i); return W'(signed'((i*37-101)*(i[0]?-1:1))); endfunction
 for (genvar i=0;i<N;i++) begin : gm localparam logic signed [W-1:0] C=coef(i); always_ff @(posedge clk) if (st==RUN||st==LOAD) begin win[i]<= i==0?x:win[(i==0)?0:i-1]; pr[i]<=win[i]*C; end end
 always_comb begin su='0; foreach (pr[i]) su+=vld[i]?pr[i]:'0; end
 always_ff @(posedge clk) if (rst) begin st<=IDLE; cnt<='0; vld<='0; done<=0; acc<='0; end else begin done<=0; case(st) IDLE: if (start) begin st<=LOAD; cnt<=0; vld<='0; end LOAD: begin vld<={vld[N-2:0],1'b1}; cnt<=cnt+1; if (cnt==N-1) st<=RUN; end RUN: begin acc<=su; if (!start) st<=FLUSH; end FLUSH: begin vld<=vld<<1; if (vld==0) begin st<=IDLE; done<=1; end end endcase end
endmodule
