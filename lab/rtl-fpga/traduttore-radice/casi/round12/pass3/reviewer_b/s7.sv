module s7(input clk, input a, input [2:0] n, input [7:0] d, output reg [7:0] q);
  function automatic [7:0] f(input [2:0] k, input [7:0] x); if (k == 0) f = x; else f = f(k - 3'd1, x ^ {5'b0,k}); endfunction
  reg ar; 
  always @(posedge clk) begin ar <= a; if ($sampled(a)) q <= f(n, d); end
endmodule
