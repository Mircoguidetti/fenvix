module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_ff @(posedge clk) begin if (p[0]) begin y1 <= y1 ^ (b & b); if (b == 3) begin v[6 + p[1:0]] <= p; v[6] <= b; v[6 +: 6] <= ~b; end else begin y1 <= y1 ^ (a ^ u); y1[1] <= v[6 + p[1:0]] ^ a[0]; v[6 + p[0] +: 2] <= ~a; v[8 +: 3] <= ~a; end v[6 +: 6] <= b; if (p[0]) begin v[8] <= ~b; y1 <= y1 ^ ~s; end end else begin v[6 +: 6] <= ~b; y1[1] <= v[6 +: 6] ^ u[0]; end v[6 +: 4] <= (a[0] ? p : s); v[6 +: 6] <= ~u; end
 always_ff @(posedge clk) begin y0 <= y0 ^ s; y0 <= y0 ^ a; end
 assign o = v;
endmodule
