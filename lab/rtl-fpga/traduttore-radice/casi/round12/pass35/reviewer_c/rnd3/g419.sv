module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_ff @(posedge clk) begin v[8 +: 4] <= ~b; y1[0] <= v[8 + p[0] +: 2] ^ s[0]; end
 always_ff @(posedge clk) begin y0[0] <= v[0 + p[2:0]] ^ u[0]; v[0 + p[2:0]] <= ~u; y0[2] <= v[0 + p[2:0]] ^ u[0]; if (p[0]) begin v[3 +: 2] <= ~p; y0 <= y0 ^ (u < 3 ? u : u); end end
 assign o = {v[7:0], v[15:8]};
endmodule
