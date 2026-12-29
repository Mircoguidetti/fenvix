module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 always_comb begin v[0 +: 8] = ~a; y0 = (a[0] ? p : a); v[0 +: 8] = ~b; v[2] = (s[1] ? a : p); end
 always_comb begin v[8 +: 8] = p; y1 = (s & s); v[8 +: 8] = (a[0] ? a : a); v[9] = a; v[11] = (b ^ u); v[11 +: 5] = a; end
 assign o = v;
endmodule
