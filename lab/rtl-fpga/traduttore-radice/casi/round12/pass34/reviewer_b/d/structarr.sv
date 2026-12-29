module t(input logic clk, rst, input logic [1:0] i, k, input logic [15:0] d, input logic we, output logic [15:0] o, output logic [3:0] v, output logic [7:0] s);
 typedef struct packed { logic v; logic signed [6:0] a; logic [1:0][3:0] n; } e_t; e_t q [4]; e_t c; always_comb begin c = q[k]; c.n[i[0]] = c.n[i[0]] + 1; if (c.a < 0) c.a = -c.a; o = c; for (int j=0;j<4;j++) v[j] = q[j].v; s = q[i].a + q[k].a; end
 always_ff @(posedge clk) if (rst) q <= '{default: '{v:0, a:-3, default:'1}}; else if (we) begin q[i] <= d; q[k].n[1] <= d[3:0]; q[k].v <= ~q[k].v; end
endmodule
