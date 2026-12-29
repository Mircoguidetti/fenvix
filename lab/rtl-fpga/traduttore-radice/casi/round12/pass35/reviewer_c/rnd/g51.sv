module t #(parameter int K = 0)(input clk, input [3:0] a, b, input [2:0] p, output logic [3:0] y0, y1, output [7:0] o);
 logic [7:0] v; logic [3:0] s; logic [2:0] u; function automatic logic [1:0] f(input logic [1:0] x); f = x + K; if (x[0]) f = ~f; endfunction
 always_ff @(posedge clk) begin s <= s + a; u <= p ^ K; end
 assign v[0 +: 4] = ~a; assign y0 = (u < 3 ? u : b);
 always_ff @(posedge clk) begin y1[3] <= v[4 + p[1:0]] ^ s[0]; y1 <= y1 ^ (a[0] ? u : b); y1 <= y1 ^ ~u; end
 assign o = {v[3:0], v[7:4]};
endmodule
