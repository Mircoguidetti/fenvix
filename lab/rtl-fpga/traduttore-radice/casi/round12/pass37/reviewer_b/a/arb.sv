module arb #(parameter N=6)(input clk,rst,input [N-1:0] req, output logic [N-1:0] gnt, input [N-1:0][15:0] d, output logic [15:0] q, output logic [N-1:0][2:0] cr, input [N-1:0] ret);
  logic [$clog2(N)-1:0] ptr; logic [2*N-1:0] dbl;
  always_comb begin dbl={req,req} & ~({req,req}-(2*N)'(1<<ptr)); gnt = dbl[N-1:0]|dbl[2*N-1:N]; q='0; for(int i=0;i<N;i++) if(gnt[i]) q |= d[i]; end
  always_ff @(posedge clk or posedge rst) if(rst) begin ptr<=0; for(int i=0;i<N;i++) cr[i]<=3'd4; end else begin
    for(int i=0;i<N;i++) begin if(gnt[i]) ptr <= i==N-1?0:3'(i+1); 
     case({gnt[i],ret[i]}) 2'b10: cr[i]<=cr[i]-1; 2'b01: cr[i]<=cr[i]+1; default:; endcase end end
endmodule
