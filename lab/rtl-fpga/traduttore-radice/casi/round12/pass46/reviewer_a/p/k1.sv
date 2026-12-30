// two processes with a function that swaps
module k1(input clk, input s, input [7:0] a, b, output logic [7:0] p, q, r, t);
 function automatic logic [15:0] sw(input [7:0] x, y); logic [7:0] u, v; u = x; v = y; if (u > v) {u, v} = {v, u}; return {u, v}; endfunction
 always_ff @(posedge clk) {p, q} <= sw(a, b);
 always_ff @(posedge clk) if (s) {r, t} <= sw(p, a);
endmodule
