module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_latch if (!clk) begin v[0 +: 8] = (s[1] ? u : a); y0 = 0; y0[1:0] = f(v[0 +: 7]); y0[0] = v[0 +: 8] ^ a[0]; y0[1] = v[1 +: 2] ^ u[0]; v[4] = b; end
 always_latch if (s[0]) begin v[8 +: 8] = b; y1 = 0; v[12 +: 2] = p; v[10] = (a[0] ? b : a); end
 assign o = v;
endmodule
