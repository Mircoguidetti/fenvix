module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[8 +: 8] = (p + u); y1 = a; y1[3:2] = (p[0] ? s : b); v[9] = (p & p); end
 always_comb begin v[0 +: 8] = (s | b); y0 = u; v[0 +: 8] = (s - b); y0[3:2] = ~u; y0[0] = v[0 + p[2:0]] ^ a[0]; y0[1:0] = f(v[0 +: 8]); end
 assign o = v;
endmodule
