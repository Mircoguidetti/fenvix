module g3(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] g; logic [7:0] m[4];
  function automatic [1:0] nxt(input [7:0] x); g = g + 1; nxt = x[1:0] ^ g[1:0]; endfunction
  always_ff @(posedge clk) begin g = a; m[nxt(b)] <= g; m[nxt(a)][nxt(b)] <= 1; end
  assign y = m[0] ^ m[1]; assign z = m[2] ^ m[3];
endmodule
