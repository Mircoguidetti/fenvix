// first free slot among 4 with a function written with a counter in the condition
module f1 (input clk, input [7:0] m, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
  task automatic pack(input [7:0] m, input [3:0] v, output [3:0] s); int k; s = 0; k = -1; for (int i = 0; i < 4; i++) begin if (++k == 2) k = 3; s[k] = v[i] & m[i]; end endtask
  always_ff @(posedge clk) begin logic [3:0] t; pack(m, a, t); y <= t; end
  function automatic [3:0] f(input [3:0] v); int k; f = 0; k = 0; for (int i = 0; i < 4; i++) begin if (k++ < 2) f[k] = v[i]; else f[k] = ~v[i]; end endfunction
  always_ff @(posedge clk) z <= f(a);
endmodule
