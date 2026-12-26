// t - clk=2
module t(input clk, rst_n, input a,b,c, output reg [2:0] o);
 parameter IDLE=0,RUN=1,WAITS=2,DONE=3; reg [3:0] st, nx; reg [4:0] cnt;
 always @(posedge clk or negedge rst_n) if(!rst_n) begin st<=4'b0; st[IDLE]<=1'b1; end else st<=nx;
 always @(*) begin nx=4'b0; case(1'b1) // synopsys full_case parallel_case
  st[IDLE]: if(a) nx[RUN]=1; else nx[IDLE]=1; st[RUN]: if(b) nx[WAITS]=1; else if(c) nx[DONE]=1; else nx[RUN]=1; st[WAITS]: if(cnt==0) nx[RUN]=1; else nx[WAITS]=1; st[DONE]: nx[IDLE]=1; endcase end
 always @(posedge clk or negedge rst_n) if(!rst_n) cnt<=5'd9; else if(nx[WAITS]) cnt<=cnt-1; else cnt<=5'd9;
 always @(posedge clk) case(1'b1) nx[RUN]: o<=1; nx[WAITS]: o<=2; nx[DONE]: o<=4; default: o<=0; endcase
endmodule
