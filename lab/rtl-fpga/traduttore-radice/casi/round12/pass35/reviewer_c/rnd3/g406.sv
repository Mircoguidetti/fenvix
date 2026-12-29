module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 assign v[6 +: 6] = (~b + a); assign y1 = (p & b);
 always_comb begin v[0 +: 6] = (a + b); y0 = (s | a); v[2 +: 4] = ~a; if (b == 3) begin y0[3] = v[0 +: 3] ^ a[0]; y0[1:0] = f(v[0 +: 6]); end else begin v[0 +: 4] = (b | u); y0[1:0] = f(v[0 +: 5]); v[0 + p[1:0]] = b; end end
 assign o = v;
endmodule
