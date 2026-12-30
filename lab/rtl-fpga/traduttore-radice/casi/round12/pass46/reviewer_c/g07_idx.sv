// indexes as they are written in real designs: i - 1, i + 1, memories of 12 or 48 words, wide indexes, casts with a name, up vectors
package ip; parameter int D = 12, L = 48; typedef logic [$clog2(D)-1:0] d_t; typedef logic [$clog2(L)-1:0] l_t; typedef enum logic [1:0] {P0, P1, P2, P3} e_t; endpackage
module g07 import ip::*; (input logic clk, we, input logic [15:0] ad, input logic [7:0] d, input d_t p, input l_t t, input e_t e, input logic [0:47] up, input logic [2:0] s, output logic [7:0] q0, q1, q2, output logic b0, b1, b2, output logic [3:0] nb, output logic [47:0] oh, output logic [0:47] ou, output logic [3:0][7:0] pe);
  logic [7:0] m [D], r [L]; d_t p1; assign p1 = p == D - 1 ? '0 : p + 1'b1;
  always_ff @(posedge clk) if (we) begin m[p] <= d; r[ad[5:0]] <= d; r[l_t'(ad + 16'd3)] <= ~d; pe[e] <= d; end
  always_ff @(posedge clk) begin q0 <= m[p1]; q1 <= r[ad / 3]; q2 <= r[t - 1]; b0 <= up[t]; b1 <= up[t + 1]; b2 <= oh[ad]; nb <= up[4 * s +: 4]; end
  always_comb begin oh = '0; oh[t] = we; ou = '0; ou[t +: 4] = d[3:0]; for (int i = 0; i < 48; i++) if (i > 0 && up[i - 1] && i < 32'(p)) ou[i] = 1; end
endmodule
