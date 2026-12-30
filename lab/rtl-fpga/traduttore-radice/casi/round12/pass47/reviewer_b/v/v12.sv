// enum methods, packed union, unpacked array ports, type parameter, do while, function with output args
package v12_p; typedef enum logic [2:0] {A=0, B=2, C=3, D=7} e_t; typedef union packed { logic [15:0] w; struct packed { logic [7:0] h; logic [3:0] m, l; } s; logic [3:0][3:0] n; } u_t; endpackage
module v12_s #(parameter type T = logic [3:0], parameter int N = 4)(input T i [N], input logic [$clog2(N)-1:0] s, output T o, output T mx); always_comb begin o = i[s]; mx = i[0]; for (int k=1;k<N;k++) if (i[k] > mx) mx = i[k]; end endmodule
module v12 import v12_p::*;(input logic clk, rst, input logic [15:0] d, input logic [2:0] k, output e_t st, output u_t u, output logic [3:0] o, mx, lz, output logic [15:0] bcd, output logic signed [15:0] sm);
  logic [3:0] a [4]; e_t nx; always_comb for (int i=0;i<4;i++) a[3-i] = u.n[i];
  v12_s #(.N(4)) s(.i(a), .s(k[1:0]), .o, .mx); logic signed [15:0] xs [1:3];
  v12_s #(.T(logic signed [15:0]), .N(3)) s2(.i(xs), .s(d[1:0] == 3 ? 2'd1 : d[1:0]), .o(), .mx(sm)); assign xs = '{$signed(u.w), $signed(d), 16'sh8001 + 16'(signed'(k))};
  function automatic void clz(input logic [15:0] v, output logic [3:0] n, output logic z); int i; i = 15; n = 0; z = 1; do begin if (v[i]) begin z = 0; break; end n++; i--; end while (i >= 0); if (z) n = '1; endfunction
  logic z; always_comb begin clz(u.w, lz, z); nx = st; case (st) A: if (k[0]) nx = st.next(); B, C: nx = k[1] ? st.next(2) : k[2] ? st.prev() : st.last(); default: nx = z ? st.first() : D; endcase end
  always_comb begin automatic logic [15:0] b = 0; for (int i=12;i>=0;i--) begin for (int j=0;j<4;j++) if (b[j*4+:4] >= 5) b[j*4+:4] += 3; b = {b[14:0], u.w[i]}; end bcd = b; end
  always_ff @(posedge clk) if (rst) begin st <= A; u <= '0; end else begin st <= nx; if (k[2]) u.s.m <= d[3:0]; else if (k[1]) u.n[k[1:0]] <= ~d[7:4]; else u.w <= d + 16'(st); end
endmodule
