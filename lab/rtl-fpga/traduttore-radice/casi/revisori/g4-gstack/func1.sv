module t(input clk, input a, input [3:0] x, output logic [3:0] q);
  function automatic void wr(input [3:0] v); q <= v; endfunction
  always_ff @(posedge clk) if (a) wr(x);
endmodule
