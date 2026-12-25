package pk_case_276401305; typedef enum logic [1:0] {S0, S1, S2, S3} st_t; typedef struct packed { logic [1:0] f0; logic [8:0] f1; logic [15:0] f2; logic signed [16:0] f3; logic [1:0][6:0] v; } s_t;
 typedef union packed { s_t s; logic [57:0] b; } u_t; endpackage
module m0_case_276401305 import pk_case_276401305::*; (input logic clk, rst, input s_t i, input logic [7:0] x, output s_t o, output logic [7:0] y);
 s_t q, d; u_t u; logic [7:0] n, cnt; s_t mem [4]; st_t st; logic [1:0] wp, rp; logic [15:0] acc, w; logic [7:0] arr [4]; logic [3:0] fl;
 logic en_l; always_latch if (!clk) en_l = x[0] | fl[0]; wire gck = clk & en_l;
 function automatic logic [15:0] fn0(input logic [15:0] a, b, input logic [2:0] m); logic [15:0] t; t = a; for (int z=0; z<6; z++) begin if (z==3) break; if (b[z]) continue; t = {t[14:0], t[15]^b[z]}; if (t[3:0] == 15) return t ^ 16'(m); end fn0 = t + m; endfunction
 task automatic tk0(input logic [7:0] a, inout logic [15:0] g, output logic c); {c, g} = g + a; if (a[7]) g[7:0] = ~g[7:0]; else g[11 -: 4] = a[3:0]; endtask
 always_comb begin d = q; n = x; d.v[x[0]] = ((mem[rp].v | q.f1[7:0]) + {cnt[0], n}); d.v[x[0]] = $signed(q.f1[7:2]); if (((q.v[1][1:1] <= q.v[1][0]) ^ (i.f3 > arr[x[1:0]][1]))) d.f3 = (((q.v[1] >> cnt) == (i.v[0] << n)) ? -(q.v[5:0]) : (cnt[6:5] <<< q)); case (st) S0: d.f0 = q.f2[0]; S1, S2: n = {mem[rp].v[13:11], q.f0}; default: d.v = ((x[7:3] >= i.v[0]) ? arr[2][4:4] : q[57:53]); endcase if (^(arr[x[1:0]])) d.f0 = $onehot(i.f0); end
 assign u.b = (-3 - {i.f2, i.f3});
 always_ff @(posedge gck) if (rst) begin q <= '0; st <= S0; cnt <= 0; acc <= '1; end else begin q <= d; cnt <= cnt + 1; case (st) S0: if (((q.f1[8:2] << i.f2) == $onehot(acc))) st <= S1; S1: st <= ((i.v[0][1] <= q.f3) || (acc inside {[2:9], 8'h13})) ? S2 : S0; S2: begin st <= st_t'(i.f3); acc <= x[3:0]; end default: st <= S0; endcase if ((~|(q.f0) || (i.v[1][4:0] > i.v[1][3:2]))) {acc[7:0], q.f1} <= {q.v, arr[2]}; if (((((q.v != i.f1) ^ (arr[x[1:0]] < mem[rp].v[9:7])) || (i.f1 >= mem[rp].v)) && !(i.f3))) q.v[x[0]] <= q; end
 always_ff @(posedge gck) begin if ((i.f2 != i.f1)) mem[wp] <= d; if (rst) wp <= 0; else wp <= wp + x[0]; end
 assign rp = n; always_ff @(posedge clk) begin arr[x[1:0]] <= n; fl <= {fl[2:0], (u.b[46:44] != i.f0[0])}; end
 assign w = fn0(q.f2[14:13], acc, x); assign y = (-(q.v[0][3:1]) / n);
 always_comb begin o = mem[rp]; o.v = mem[rp].f0; end
endmodule
module case_276401305(input logic clk, rst, input logic [57:0] s0, input logic [7:0] x, output logic [57:0] o, output logic [7:0] y);
 wire [7:0] y0 = x; wire [57:0] s1; wire [7:0] y1; m0_case_276401305 u0(.clk, .rst, .i(s0), .x(y0), .o(s1), .y(y1));
 assign o = s1; assign y = y1;
endmodule
