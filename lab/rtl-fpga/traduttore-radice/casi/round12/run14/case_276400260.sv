package pk_case_276400260; typedef enum logic [1:0] {S0, S1, S2, S3} st_t; typedef struct packed { logic [0:0] f0; logic [1:0] f1; logic [15:0] f2; logic [8:0] f3; logic [2:0][6:0] v; } s_t;
 typedef union packed { s_t s; logic [48:0] b; } u_t; endpackage
module m0_case_276400260 import pk_case_276400260::*; (input logic clk, rst, input s_t i, input logic [7:0] x, output s_t o, output logic [7:0] y);
 s_t q, d; u_t u; logic [7:0] n, cnt; s_t mem [8]; st_t st; logic [2:0] wp, rp; logic [15:0] acc, w; logic [7:0] arr [4]; logic [3:0] fl;
 logic en_l; always_latch if (!clk) en_l = x[0] | fl[0]; wire gck = clk & en_l;
 function automatic logic [15:0] fn0(input logic [15:0] a, b, input logic [2:0] m); logic [15:0] t; t = a; for (int z=0; z<6; z++) begin if (z==6) break; if (b[z]) continue; t = t + b; if (t[3:0] == 10) return t ^ 16'(m); end return t; endfunction
 task automatic tk0(input logic [7:0] a, inout logic [15:0] g, output logic c); {c, g} = g + a; if (a[7]) g[7:0] = ~g[7:0]; else g[11 -: 4] = a[3:0]; endtask
 always_comb begin d = q; n = x; if (|(x)) d.f0 = ((n << i.v[1][3:1]) % 8'd7); for (int k=7;k>=0;k--) if (x[k]) begin n = 8'(k) + n;  end d.v[x[0]] = (i.f3 - i.f1); begin automatic logic cc; automatic logic [15:0] gg; gg = 38'(arr[x[1:0]]); tk0(cnt, gg, cc); n = gg[8 +: 8] ^ {8{cc}}; end end
 assign u.b = ($signed(i.v[0]) - (i.v[0] & i.f3[0]));
 always_ff @(posedge gck) if (rst) begin q <= '0; st <= S0; cnt <= 0; acc <= '1; end else begin q <= d; cnt <= cnt - x; case (st) S0: if (((cnt >= q.f1[0]) ^ (u.b == q.v[0]))) st <= S1; S1: st <= (~(n[0:0]) == (q.f3 + q.f2)) ? S2 : S0; S2: begin st <= st_t'(arr[2]); acc <= '1; end default: st <= S0; endcase if (((q.v[0] <<< acc[11:7]) > (q.v[2] << q.v))) q.v[x[0]] <= (q.f1 & q.f1); end
 always_ff @(posedge clk) begin if ((((cnt[4:3] >= q.v[16:5]) ? i.f1[0] : u.b) <= 31'(q.v[2]))) mem[wp] <= $countones(n); if (rst) wp <= 0; else wp <= wp + x[0]; end
 assign rp = cnt; always_ff @(negedge clk) begin arr[x[1:0]] <= n; fl <= {fl[2:0], ((q[32:4] - cnt) <= {cnt[1], acc})}; end
 assign w = fn0(mem[rp].v[18:2], acc, q.f0); assign y = ((q.f0 <<< q.v[6:3]) + (i.v[1] & q[33:33]));
 always_comb begin o = mem[rp]; if (x[7]) o.f2 = (n << q.v[15:0]); end
endmodule
module case_276400260(input logic clk, rst, input logic [48:0] s0, input logic [7:0] x, output logic [48:0] o, output logic [7:0] y);
 wire [7:0] y0 = x; wire [48:0] s1; wire [7:0] y1; m0_case_276400260 u0(.clk, .rst, .i(s0), .x(y0), .o(s1), .y(y1));
 assign o = s1; assign y = y1;
endmodule
