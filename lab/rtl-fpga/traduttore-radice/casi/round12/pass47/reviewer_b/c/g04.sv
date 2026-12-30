// the place is kept first in a variable of the process, or of a function, or comes from an argument
module g04(input logic clk, input logic [1:0] a, input logic [95:0] d, output logic [95:0] y, z, u, output logic [127:0] w);
  logic [95:0] m [4], n [4], q [4]; typedef struct packed {logic [1:0] nx; logic [125:0] p;} e_t; e_t l [4];
  always_ff @(posedge clk) begin logic [1:0] k; k = m[a][1:0]; m[k] = d ^ 96'(k); y <= m[a]; end
  always_comb begin automatic logic [1:0] k; for (int i = 0; i < 4; i++) n[i] = {d[63:0], d[95:64]} ^ 96'(i); k = n[a][1:0]; n[k] = d; z = n[a]; end
  function automatic void put(input logic [1:0] k, input logic [95:0] x); q[k] = x; endfunction
  always_ff @(posedge clk) begin put(q[a][33:32], d); u <= q[~a]; end
  always_ff @(posedge clk) begin l[l[a].nx].p[95:0] = d; l[l[a].nx].nx = l[a].nx + a; w <= l[a]; end
endmodule
