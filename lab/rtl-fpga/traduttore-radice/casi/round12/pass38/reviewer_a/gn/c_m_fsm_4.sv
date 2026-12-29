//C clk=2 rn
typedef enum logic [1:0] {S0, S1, S2, S3} st_c_m_fsm_4; typedef struct packed {logic [7:0] d; logic [2:0] id; logic v;} en_c_m_fsm_4;
module c_m_fsm_4(input clk, input rn, v, p, clr, input [7:0] a, b, output logic [7:0] o, output [7:0] y, output [1:0] s, output [11:0] h);
st_c_m_fsm_4 st, nx; en_c_m_fsm_4 q [7]; logic [2:0] wp, rp; logic [3:0] cnt; logic [$clog2(7+1)-1:0] n; logic fl, full, empty; logic [7:0] bm; logic [7:0] ac; assign full = n == 7, empty = n == 0;
function automatic logic [2:0] inc(input logic [2:0] p); inc = p == 6 ? 0 : p + 1; endfunction
always_comb begin nx = st; fl = 0; priority case (st) S0: nx = full ? S2 : S1; S1: begin nx = S0; if (|a[3:1]) nx = S2; fl = |a[3:1]; end S2: nx = v ? S1 : S3; S3: if (a[0]) nx = S1; default: nx = S0; endcase end
always_ff @(posedge clk) if (!rn) st <= S0; else st <= clr ? S1 : nx;
always_ff @(posedge clk) if (!rn) begin wp <= 0; rp <= 0; n <= 0; for (int i = 0; i < 7; i++) q[i].v <= 0; end else begin if (v && !full) begin q[wp] <= '{d: 8'(a), id: b[2:0], v: 1'b1}; wp <= inc(wp); end if (p && !empty) begin q[rp].v <= 0; rp <= inc(rp); end case ({v && !full, p && !empty}) 2'b10: n <= n + 1; 2'b01: n <= n - 1; default: ; endcase if (clr) q[0].id <= 0; end
always_ff @(posedge clk) begin : t logic [9:0] x; logic k; x = ac + b; k = 0; if (nx == S1) begin x = x + a; k = x[8]; end if (k) x -= 3; ac <= x[7:0]; cnt <= clr ? 4'd9 : cnt - (k | v); bm[cnt[2:0]] <= 1; if (p) bm[b[2:0]] <= 0; end
assign s = nx; assign y = bm ^ cnt ^ 8'(n); assign h = q[rp]; always_comb begin o = ac; for (int i = 6; i >= 0; i--) if (q[i].id == a[2:0]) begin o = q[i].d; break; end end
endmodule
