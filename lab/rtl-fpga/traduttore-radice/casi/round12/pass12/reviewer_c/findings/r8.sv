module r8(input clk, input [3:0] a, output logic y);
  function automatic logic fq(input [2:0] p); logic u; for (int i = 0; i < 3; i++) begin if (p[i]) begin u = p[(i+1)%3]; break; end end return |p ? u : 1'b0; endfunction
  assign y = fq({a[0], a[1], a[2]});
endmodule
