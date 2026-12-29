module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_ff @(posedge clk) begin y0 <= y0 ^ a; v[0 +: 4] <= (u ^ u); end
 always_ff @(posedge clk) begin y1[0] <= v[4 + p[1:0]] ^ u[0]; if (b == 3) begin v[4 +: 4] <= (p | s); v[4 + p[1:0]] <= (p | a); end else begin for (int i=0; i<4; i++) v[4+i] <= a[i%4]; v[4 +: 4] <= a; y1 <= y1 ^ s; y1 <= y1 ^ b; end y1[1] <= v[5 +: 3] ^ u[0]; end
 assign o = v;
endmodule
