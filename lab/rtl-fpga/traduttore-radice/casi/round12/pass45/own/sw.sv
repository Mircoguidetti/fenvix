module sw1(input clk, input [7:0] a, b, c, input e, output logic [7:0] p, q, r, s, t);
 function automatic logic [15:0] srt(input logic [7:0] u, v); logic [7:0] g, l; {g, l} = {u, v}; if (g < l) {g, l} = {l, g}; return {g, l}; endfunction
 always_ff @(posedge clk) {p, q} <= srt(a ^ q, b);
 always_ff @(posedge clk) if (e) {r, s} <= srt(a ^ p, c);
 always_ff @(negedge clk) t <= srt(p, r) >> 4;
endmodule
module sw2(input clk, input [7:0] a, b, c, input e, output logic [7:0] p, q, r, s, output logic [15:0] t);
 function automatic logic [15:0] srt(input logic [7:0] u, v); logic [7:0] g, l; {g, l} = {u, v}; if (g < l) {g, l} = {l, g}; return {g, l}; endfunction
 always_ff @(posedge clk) {p, q} <= srt(a ^ q, b);
 always_ff @(posedge clk) if (e) {r, s} <= srt(a ^ p, c);
 assign t = srt(p ^ a, r) ^ srt(q, s);
endmodule
module sw3(input clk, input [7:0] a, b, output logic [7:0] p, q);
 logic [7:0] g, l;
 always @(posedge clk) begin {g, l} = {a, b}; if (a < b) {g, l} = {l, g}; p <= g; end
 always @(posedge clk) begin {l, g} = {b, a}; if (a > b) {l, g} = {g, l}; q <= l; end
endmodule
