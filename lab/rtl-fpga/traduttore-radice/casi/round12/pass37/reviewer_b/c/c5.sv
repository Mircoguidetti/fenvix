module c5(input clk,rst,input [3:0] req,input rdy,output logic [3:0] g,output logic [1:0] w,output logic v,input [3:0][511:0] d,output logic [511:0] q,output logic [63:0] ecc,output logic par);
 logic [1:0] last; logic lock;
 function automatic logic [1:0] pick(input [3:0] r,input [1:0] l); for(int i=1;i<=4;i++) if(r[2'(l+i)]) return 2'(l+i); return l; endfunction
 always_comb begin w=lock?last:pick(req,last); v=|req; g='0; g[w]=v&rdy; end
 always_ff @(posedge clk) if(rst) begin last<=0; lock<=0; q<='0; end else begin if(v) last<=w; lock<=v&~rdy; if(v&rdy) q<=d[w]; end
 always_comb begin for(int i=0;i<64;i++) ecc[i]=^q[i*8+:8]; par=^ecc; end
endmodule
