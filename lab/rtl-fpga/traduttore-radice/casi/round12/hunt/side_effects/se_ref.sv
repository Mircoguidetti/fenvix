module se_ref(input clk, input [7:0] a, output logic [7:0] q, r);
  function automatic void f(ref logic [7:0] x, input [7:0] y); x = x + y; endfunction
  logic [7:0] m [0:1];
  always_ff @(posedge clk) begin f(m[0], a); f(m[1], m[0]); f(m[0], m[1]); q <= m[0]; r <= m[1]; end
endmodule
