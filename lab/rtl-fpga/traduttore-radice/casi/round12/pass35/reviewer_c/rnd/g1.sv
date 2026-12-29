module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= s; end
 always_comb begin v[0 +: 4] = ~a; y0 = (b | s); y0[3:2] = ~b; for (int i=0; i<4; i++) v[0+i] = s[i%4]; for (int i=0; i<4; i++) y0[i%4] = v[0 + ((i + p) % 4)]; v[1 +: 2] = (a[0] ? b : a); end
 assign v[4 +: 4] = a; assign y1 = (p[0] ? s : u);
 assign o = {v[3:0], v[7:4]};
endmodule
