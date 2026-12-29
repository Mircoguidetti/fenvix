module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_comb begin v[0 +: 4] = a; y0 = ~p; v[0 +: 4] = (a[0] ? b : u); for (int i=0; i<4; i++) y0[i%4] = v[0 + ((i + p) % 4)]; y0[3] = v[0 + p[1:0]] ^ s[0]; y0[1:0] = f(v[0 +: 4]); end
 always_comb begin v[4 +: 4] = ~a; y1 = (a & p); y1[3:2] = (p - a); if (b == 3) begin v[4 +: 4] = a; if (p[0]) begin v[4 +: 4] = ~b; v[6 +: 2] = (b | b); end else begin for (int i=0; i<4; i++) v[4+i] = a[i%4]; v[6] = ~b; v[4 + p[0] +: 2] = a; y1[2] = v[6 +: 1] ^ s[0]; end v[4 + p[1:0]] = (a & s); v[4 +: 4] = (b & a); end else begin y1[0] = v[4 +: 4] ^ u[0]; v[4 + p[1:0]] = (a[0] ? a : u); y1[2] = v[7] ^ s[0]; end end
 assign o = v;
endmodule
