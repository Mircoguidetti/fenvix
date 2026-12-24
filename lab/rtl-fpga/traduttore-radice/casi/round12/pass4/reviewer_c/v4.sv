module v4(input clk, input en, input [3:0] v, input [1:0] j, input [7:0] a, b, output logic [7:0] y);
  function automatic [7:0] pick(input [7:0] x);
    logic [7:0] t [0:1];
    t[0]=x; t[1]=~x;
    if (v[0]) return t[j[0]];
    return x;
  endfunction
  always_comb if (en) y = pick(a); else y = b;
endmodule
