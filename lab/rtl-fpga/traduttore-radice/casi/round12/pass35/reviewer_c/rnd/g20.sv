module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [15:0] o);
 logic [15:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 assign v[8 +: 8] = ((a ^ p) - (a & a)); assign y1 = a;
 always_comb begin v[0 +: 8] = ~a; y0 = ~s; v[0 + p[2:0]] = ~b; y0[1] = v[0 + p[2:0]] ^ a[0]; end
 assign o = v;
endmodule
