module t(input clk, input signed [31:0] i, output logic [63:0] q);
  function automatic logic signed [31:0] f(logic signed [31:0] x, y); return x / y; endfunction
  always_comb begin logic signed [31:0] s; s = 0; for (int k = 1; k > -2; k -= 2) s = s ^ (32'sh80000000 / k); q = {s, f(32'sh80000000, -32'sd1)} ^ {2{i}}; end
endmodule
