module v5(input clk, input en, input [3:0] v, input [1:0] j, input [7:0] a, b, output logic [7:0] y);
  function automatic [7:0] pick(input [7:0] x);
    logic [7:0] t [0:1];
    t[0]=x; t[1]=~x;
    for (int k=0;k<2;k++) if (v[k]) return t[j[0]];
    return x;
  endfunction
  always_comb if (en) y = pick(a); else y = b;
endmodule
