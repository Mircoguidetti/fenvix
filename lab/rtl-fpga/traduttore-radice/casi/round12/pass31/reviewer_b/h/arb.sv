module arb #(parameter N=7)(input clk, input rst, input [N-1:0] req, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx, output logic any);
  logic [N-1:0] mask; logic [2*N-1:0] dbl, dg; 
  always_comb begin dbl = {req, req & mask}; dg = dbl & ~(dbl - 1); gnt = dg[N-1:0] | dg[2*N-1:N]; any = |req; idx='0; foreach(gnt[i]) if(gnt[i]) idx = i[$clog2(N)-1:0]; end
  always_ff @(posedge clk) if(rst) mask <= '1; else if (any) mask <= ~((gnt - 1'b1) | gnt);
endmodule
