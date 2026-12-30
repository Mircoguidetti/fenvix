module s5(input clk, input [7:0] a, b, c, output logic [7:0] p, q, r, s);
 function automatic logic [15:0] srt(input logic [7:0] u, v); logic [7:0] g, l; {g, l} = {u, v}; if (g < l) {g, l} = {l, g}; return {g, l}; endfunction
 always_ff @(posedge clk) {p, q} <= srt(a ^ q, b);
 always_ff @(posedge clk) {r, s} <= srt(a ^ p, c);
endmodule
