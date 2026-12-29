module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_ff @(posedge clk) begin if (p[0]) begin for (int i=0; i<8; i++) v[0+i] <= b[i%4]; y0[2] <= v[2 +: 6] ^ a[0]; y0[1] <= v[0 +: 8] ^ u[0]; end else begin for (int i=0; i<8; i++) v[0+i] <= b[i%4]; y0[2] <= v[0 + p[2:0]] ^ s[0]; end v[0 + p[0] +: 2] <= ~s; end
 always_ff @(posedge clk) begin y1 <= y1 ^ ~u; v[12] <= ~s; v[13 +: 3] <= a; y1 <= y1 ^ (s[1] ? s : b); end
 assign o = v;
endmodule
