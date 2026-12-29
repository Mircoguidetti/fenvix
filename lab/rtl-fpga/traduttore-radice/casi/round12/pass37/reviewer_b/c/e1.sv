// wide accumulate with byte lanes, struct-of-arrays, generate-if, localparam funcs, streaming ops, casting
package pk; typedef struct packed {logic v; logic [3:0][8:0] l;} pt; function automatic pt mk(logic [31:0] x,logic v); mk.v=v; for(int i=0;i<4;i++) mk.l[i]={^x[8*i+:8],x[8*i+:8]}; endfunction endpackage
module e1 import pk::*;(input clk,input [31:0] x,input v,output pt p,output logic [31:0] sw,output logic [31:0] rv,output logic perr,input fl,output logic [3:0] pe);
 always_ff @(posedge clk) begin p<=mk(x,v); if(fl) p.l[x[1:0]][8]<=~p.l[x[1:0]][8]; end
 always_comb begin sw={<<8{x}}; rv={<<{x}}; for(int i=0;i<4;i++) pe[i]=p.v&&(^p.l[i]); perr=|pe; end
endmodule
