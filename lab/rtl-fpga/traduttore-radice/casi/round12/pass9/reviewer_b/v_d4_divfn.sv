module t(input clk, input signed [31:0] i, output logic signed [31:0] p, output logic signed [31:0] q);
  function automatic logic signed [31:0] f(logic signed [31:0] x);
    f = x; for (int k = -2; k < 0; k++) f = f + 32'sh80000000 / k;
  endfunction
  assign p = f(i);
  always_ff @(posedge clk) begin int s; s = i; for (int k = 1; k > -2; k -= 2) s = s ^ (32'sh80000000 / k); q <= s; end
endmodule
