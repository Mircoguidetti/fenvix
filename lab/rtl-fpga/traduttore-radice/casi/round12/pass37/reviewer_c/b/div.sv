module divsq #(parameter int W=24) (input logic clk, rst_n, start, sgn, input logic [W-1:0] n, d, output logic busy, output logic [W-1:0] q, r, output logic [W/2-1:0] root);
  logic [$clog2(W):0] c; logic [2*W:0] pr; logic [W-1:0] dv; logic qn, rn;
  function automatic logic [W/2-1:0] isqrt(input logic [W-1:0] v); logic [W-1:0] rem; logic [W/2-1:0] rt; rem='0; rt='0;
    for (int i=W/2-1;i>=0;i--) begin rem = (rem << 2) | W'(v[2*i+:2]); if (rem >= W'({rt,2'b01})) begin rem -= W'({rt,2'b01}); rt = {rt[W/2-2:0],1'b1}; end else rt = rt << 1; end return rt; endfunction
  wire [W:0] t = pr[2*W-1:W-1] - {1'b0,dv};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy<=0;c<=0;pr<='0;dv<='0;qn<=0;rn<=0;root<='0; end
   else if (start & ~busy) begin busy<=1; c<=W; pr <= {{(W+1){1'b0}}, sgn&n[W-1] ? -n : n}; dv <= sgn&d[W-1] ? -d : d; qn <= sgn&(n[W-1]^d[W-1]); rn<=sgn&n[W-1]; root<=isqrt(n); end
   else if (busy) begin pr <= t[W] ? {pr[2*W-1:0],1'b0} : {t, pr[W-2:0], 1'b1}; c<=c-1; if (c==1) busy<=0; end
  assign q = qn ? -pr[W-1:0] : pr[W-1:0]; assign r = rn ? -pr[2*W-1:W] : pr[2*W-1:W];
endmodule
