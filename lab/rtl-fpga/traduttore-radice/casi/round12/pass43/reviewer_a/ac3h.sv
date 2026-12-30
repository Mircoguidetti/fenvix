module d3(input clk, rst, push, input [15:0] d, input [8:0] ra, output logic [16:0] y); typedef struct packed {logic v; logic [15:0] d;} e_t; e_t [511:0] q, n;
 always_comb begin n = q; for (int i=0;i<512;i++) begin n[i].d = d; n[i].v = ~q[i].v; if (q[i].v) break; n[i].d[0] = n[i].v; end end always_ff @(posedge clk) if (rst) q <= '0; else q <= n; assign y = q[ra]; endmodule
