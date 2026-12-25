module t(input clk, input [511:0] d, input v, output logic [31:0] c);
  function automatic logic [31:0] f(logic [31:0] x, logic [511:0] y); f = x; for (int i = 511; i >= 0; i--) f = {f[30:0], 1'b0} ^ ((f[31] ^ y[i]) ? 32'h04C11DB7 : 32'h0); endfunction
  always_ff @(posedge clk) if (v) c <= f(c, d);
endmodule
