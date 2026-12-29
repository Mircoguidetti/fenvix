module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [11:0] o);
 logic [11:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= u + 1; end
 always_latch if (s[0]) begin v[0 +: 6] = (a & a); y0 = 0; y0[3:2] = (s[1] ? b : a); if (u[1]) begin y0[1] = v[0 +: 6] ^ s[0]; y0[3] = v[3] ^ a[0]; end else begin v[0] = (s[1] ? b : s); y0[0] = v[1 +: 3] ^ s[0]; end y0[1] = v[0 +: 6] ^ u[0]; if (a[1]) begin y0[3:2] = (a & a); if (u[1]) begin y0[0] = v[0 +: 6] ^ a[0]; v[2] = b; v[0 + p[0] +: 2] = ~b; y0[2] = v[0 + p[0] +: 2] ^ s[0]; end y0[1:0] = f(v[0 +: 2]); end end
 assign v[6 +: 6] = b; assign y1 = p;
 assign o = {v[5:0], v[11:6]};
endmodule
