// task with early return over an array result, local array
module v3(input clk, input en, input [7:0] v, input [1:0] i, input [7:0] a, b, output logic [7:0] y);
  function automatic [7:0] pick(input [7:0] x, input [1:0] j);
    logic [7:0] t [0:3];
    t[0]=x; t[1]=~x; t[2]=x+1; t[3]=x-1;
    for (int k=0;k<4;k++) begin if (v[k]) begin t[k]=0; if (v[k+4]) return t[j]; continue; end t[k] = t[k] ^ 8'h55; end
    pick = t[j];
  endfunction
  always_comb if (en) y = pick(a, i); else y = b;
endmodule
