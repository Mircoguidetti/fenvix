// the same in a function with an array of its own
module g03(input logic clk, input logic [1:0] a, input logic [95:0] d, output logic [95:0] z);
  function automatic logic [95:0] f(input logic [1:0] a, input logic [95:0] d); logic [95:0] n [4]; for (int i = 0; i < 4; i++) n[i] = {d[63:0], d[95:64]} ^ 96'(i); n[n[a][1:0]] = d; return n[a]; endfunction
  always_ff @(posedge clk) z <= f(a, d);
endmodule
