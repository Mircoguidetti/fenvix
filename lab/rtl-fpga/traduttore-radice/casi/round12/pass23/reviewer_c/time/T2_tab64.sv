module ent #(parameter int I=0)(input [7:0] a, output [63:0] o);
  function automatic logic [63:0] f(input int x); f=0; for (int i=0;i<64;i++) f[i]=(x*(i*2+1))>>(i%8); endfunction
  localparam logic [63:0] K=f(I); assign o = a==I ? K : '0; endmodule
module top(input clk, input [7:0] a, output logic [63:0] q); wire [255:0][63:0] o; logic [63:0] r;
  for (genvar g=0;g<256;g++) begin:g_ ent #(.I(g)) u(a,o[g]); end
  always_comb begin r=0; for(int i=0;i<256;i++) r|=o[i]; end always_ff @(posedge clk) q<=r; endmodule
