module k2(input clk, input s, input [7:0] a, b, output logic [7:0] p, q, r, t, output logic [7:0] o1, o2);
 function automatic void sw(ref logic [7:0] x, ref logic [7:0] y); {x, y} = {y, x}; endfunction
 logic [7:0] m1, m2; always_comb begin m1 = a; m2 = b; if (a > b) {m1, m2} = {m2, m1}; o1 = m1; o2 = m2; end
 always_ff @(posedge clk) if (s) begin {p, q} = {q ^ a, p}; end
 always_ff @(posedge clk) begin {r, t} = {t + b, r}; end
endmodule
