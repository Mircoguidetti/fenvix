module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 assign v[6 +: 6] = ~(s[1] ? b : p); assign y1 = (s[1] ? p : s);
 always_latch if (!clk) begin v[0 +: 6] = (a[0] ? a : p); y0 = 0; v[1 +: 2] = (b ^ a); if (b == 3) begin if (a[1]) begin y0[1:0] = f(v[4]); v[0 +: 5] = (p ^ u); end else begin y0[1:0] = f(v[0 + p[1:0]]); y0[0] = v[0 + p[0] +: 2] ^ s[0]; end y0[1] = v[0 + p[1:0]] ^ u[0]; v[0 +: 6] = u; if (b == 3) begin v[0 + p[1:0]] = (b + s); y0[3:2] = ~p; v[0 + p[0] +: 2] = s; y0[1:0] = f(v[2 +: 4]); end end else begin y0[1:0] = f(v[1 +: 4]); v[0 +: 6] = ~a; v[2] = u; end y0[2] = v[0 + p[1:0]] ^ s[0]; if (u[1]) begin y0[3:2] = (p + a); y0[1:0] = f(v[2 +: 4]); if (s[0]) begin y0[3] = v[0 +: 3] ^ u[0]; y0[1:0] = f(v[1]); end else begin v[2 +: 4] = (s[1] ? b : u); y0[1:0] = f(v[0 + p[1:0]]); y0[3] = v[1 +: 5] ^ a[0]; y0[1] = v[0 +: 6] ^ a[0]; end end end
 assign o = {v[5:0], v[11:6]};
endmodule
