module v6(input clk, input en, input [3:0] v, input [1:0] j, input [7:0] a, b, output logic [7:0] y);
  function automatic [7:0] pick(input [7:0] x);
    logic [7:0] t [0:1];
    t[0]=x; t[1]=~x;
    if (v[0]) begin t[0]=0; if (v[1]) return t[j[0]]; end
    if (v[2]) begin t[1]=0; end
    return t[j[0]];
  endfunction
  always_comb if (en) y = pick(a); else y = b;
endmodule
