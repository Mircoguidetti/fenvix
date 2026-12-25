module r7(input clk, input [3:0] a, output logic [1:0] y);
  function automatic logic fq(input [2:0] p); logic u; for (int i = 0; i < 3; i++) begin if (p[i]) begin u = p[(i+1)%3]; break; end end return |p ? u : 1'b0; endfunction
  assign y[0] = a[0];
  assign y[1] = fq({y[0], a[1], a[2]});
endmodule
