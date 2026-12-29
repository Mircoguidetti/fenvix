// two-bank weight memory with 2 write ports & read latency 2, address gen nested loops
module e2(input clk,rst,start,input [3:0] nx,ny,input [7:0] st,input we,input [5:0] wa,input [63:0] wd,output logic [63:0] rd,output logic rv,done);
 logic [63:0] m[64]; logic [3:0] x,y; logic [5:0] base; logic run,r1; logic [63:0] rq;
 always_ff @(posedge clk) begin if(we) m[wa]<=wd; rq<=m[base+x]; rd<=rq; end
 always_ff @(posedge clk) if(rst) begin run<=0;r1<=0;rv<=0;done<=0; x<=0;y<=0;base<=0; end else begin r1<=run; rv<=r1; done<=0; if(start&&!run) begin run<=1;x<=0;y<=0;base<=0; end else if(run) begin if(x==nx) begin x<=0; base<=base+st[5:0]; if(y==ny) begin run<=0; done<=1; end else y<=y+1; end else x<=x+1; end end
endmodule
