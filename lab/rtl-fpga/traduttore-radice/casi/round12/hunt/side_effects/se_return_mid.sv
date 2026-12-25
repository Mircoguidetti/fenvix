module se_return_mid(input clk, input [7:0] a, output logic [7:0] q, r);
  function automatic [7:0] f(input [7:0] x); f = 1; for (int i = 0; i < 8; i++) begin if (x[i]) return f + 8'(i); f = f << 1; end f = 8'haa; endfunction
  assign q = f(a), r = f(a & 8'hf0);
endmodule
