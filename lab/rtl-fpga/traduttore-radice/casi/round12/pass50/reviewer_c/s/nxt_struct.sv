typedef struct packed { logic [3:0][3:0] n; logic [15:0] acc; enum logic [1:0] {I0, I1, I2} s; } r_t;
module nxt_struct (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
r_t q, n; always_comb begin n = q; n.acc += d; for (int i = 0; i < 4; i++) if (d[i]) n.n[i] = q.n[3-i] + 1; case (q.s) I0: if (v) n.s = I1; I1: begin n.s = I2; n.acc = '0; end I2: n.s = I0; default: n.s = I0; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '{s: I0, default: '0}; else q <= n; assign y = q.acc ^ q.n;
endmodule
