module wallace #(parameter W=8)(input logic [W-1:0] a, b, output logic [2*W-1:0] p);
  function automatic int rows(int n); return (n/3)*2 + n%3; endfunction
  function automatic int lev(int n); int l = 0; while (n > 2) begin n = rows(n); l++; end return l; endfunction
  function automatic int at(int l); int n = W; for (int i=0;i<l;i++) n = rows(n); return n; endfunction
  localparam L = lev(W); logic [2*W-1:0] t [L+1][W];
  for (genvar i=0;i<W;i++) assign t[0][i] = b[i] ? (2*W)'(a) << i : '0;
  for (genvar l=0;l<L;l++) begin : lv localparam N = at(l); for (genvar i=0;i<N/3;i++) begin assign t[l+1][2*i] = t[l][3*i]^t[l][3*i+1]^t[l][3*i+2]; assign t[l+1][2*i+1] = {(t[l][3*i]&t[l][3*i+1])|(t[l][3*i]&t[l][3*i+2])|(t[l][3*i+1]&t[l][3*i+2]), 1'b0}; end
    for (genvar i=0;i<N%3;i++) assign t[l+1][2*(N/3)+i] = t[l][3*(N/3)+i]; end
  assign p = t[L][0] + t[L][1];
endmodule
module wtree(input logic clk, input logic [7:0] a, b, output logic [15:0] p); logic [15:0] x; wallace #(8) u(a,b,x); always_ff @(posedge clk) p <= x; endmodule
