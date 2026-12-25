package pk_case_276401574; typedef enum logic [1:0] {S0, S1, S2, S3} st_t; typedef struct packed { logic [2:0] f0; logic [0:0] f1; logic signed [1:0] f2; logic [4:0] f3; logic [2:0][3:0] v; } s_t;
 typedef union packed { s_t s; logic [22:0] b; } u_t; endpackage
module m0_case_276401574 import pk_case_276401574::*; (input logic clk, rst, input s_t i, input logic [7:0] x, output s_t o, output logic [7:0] y);
 s_t q, d; u_t u; logic [7:0] n, cnt; s_t mem [16]; st_t st; logic [3:0] wp, rp; logic [15:0] acc, w; logic [7:0] arr [4]; logic [3:0] fl;
 logic en_l; always_latch if (!clk) en_l = x[0] | fl[0]; wire gck = clk & en_l;
 function automatic logic [15:0] fn0(input logic [15:0] a, b, input logic [2:0] m); logic [15:0] t; t = a; for (int z=0; z<6; z++) begin if (z==7) break; if (b[z]) continue; t = {t[14:0], t[15]^b[z]}; if (t[3:0] == 12) return t ^ 16'(m); end fn0 = t + m; endfunction
 task automatic tk0(input logic [7:0] a, inout logic [15:0] g, output logic c); {c, g} = g + a; if (a[7]) g[7:0] = ~g[7:0]; else g[11 -: 4] = a[3:0]; endtask
 always_comb begin d = q; n = x; {d.f1, n} = 39'(i.f3); d.v[x[0]] = {q.f1, acc}; if (|(arr[x[1:0]][4:4])) d.f2 = ((acc[1] << n[1]) + (u.b - arr[2])); {d.f0, n} = {q.v[1], acc[5:3]}; end
 assign u.b = (((i.f2 <= n) ? cnt[5:3] : acc) >> i.v[0][1:1]);
 always_ff @(posedge gck) if (rst) begin q <= '0; st <= S0; cnt <= 0; acc <= '1; end else begin q <= d; cnt <= cnt - x; case (st) S0: if (({q, acc} > (cnt[1] - cnt))) st <= S1; S1: st <= !(q.v[0]) ? S2 : S0; S2: begin st <= st_t'(acc[6:4]); acc <= $signed((i.v[2] * arr[2][7:6])); end default: st <= S0; endcase if (((cnt[3:1] inside {[2:9], 8'h13}) ^ !(q.f3))) {acc[7:0], q.f1} <= (8'hA5 % 3); end
 always_ff @(posedge clk) begin if (($countones(q.f3[4:3]) > 15'(acc[12:3]))) mem[wp] <= i; if (rst) wp <= 0; else wp <= wp == 15 ? 0 : wp + 1; end
 assign rp = cnt; always_ff @(negedge clk) begin arr[x[1:0]] <= n; fl <= {fl[2:0], ({q, acc[1]} >= (i.f1 % 5))}; end
 assign w = fn0(q.v[2][0:0], acc, q.f1); assign y = (~(mem[rp].v) - cnt);
 always_comb begin o = d; o.v = q.v[2]; end
endmodule
module case_276401574(input logic clk, rst, input logic [22:0] s0, input logic [7:0] x, output logic [22:0] o, output logic [7:0] y);
 wire [7:0] y0 = x; wire [22:0] s1; wire [7:0] y1; m0_case_276401574 u0(.clk, .rst, .i(s0), .x(y0), .o(s1), .y(y1));
 assign o = s1; assign y = y1;
endmodule
