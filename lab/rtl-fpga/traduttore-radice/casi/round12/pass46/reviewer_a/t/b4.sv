module b4 #(parameter N = 64)(input clk, input [N-1:0][15:0] a, output logic [15:0] y); // bfloat adder tree
 function automatic logic [15:0] add(input logic [15:0] p, q); logic [15:0] l, s; logic [10:0] ml, ms; logic [11:0] m; logic [7:0] e; logic [3:0] n; if (p[14:0] >= q[14:0]) {l, s} = {p, q}; else {l, s} = {q, p}; e = l[14:7]; ml = {1'b1, l[6:0], 3'b0}; ms = {1'b1, s[6:0], 3'b0}; ms = l[14:7] - s[14:7] > 11 ? 0 : ms >> (l[14:7] - s[14:7]); m = l[15] == s[15] ? ml + ms : ml - ms;
  if (m == 0) return 0; n = 0; for (int i = 0; i < 12; i++) if (m[i]) n = 11 - i; m <<= n; e = e + 1 - n; return {l[15], e, m[10:4]}; endfunction
 logic [2*N-1:0][15:0] t; always_comb begin t = '0; t[2*N-1:N] = a; for (int i = N - 1; i > 0; i--) t[i] = add(t[2*i], t[2*i+1]); end always_ff @(posedge clk) y <= t[1];
endmodule
