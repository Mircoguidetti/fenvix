// softmax: exp table by a constant function in a package, reciprocal, tables as localparam unpacked, multi-cycle divide
package smx; localparam int N = 4;
  function automatic logic [15:0] exp_e(int i); longint unsigned t, s; s = 65536; t = 65536; for (int k = 1; k < 9; k++) begin t = (t * i) / (16 * k); s += t; end return 16'((64'd65535 * 65536) / s); endfunction
  typedef logic [15:0] tab_t [64];
  function automatic tab_t mk(); for (int i = 0; i < 64; i++) mk[i] = exp_e(i); endfunction
  localparam tab_t EXP = mk();
  localparam logic [7:0] GELU [16] = '{0:8'h00, 1:8'hfe, 2:8'hfa, 3:8'hf5, 12:8'd90, 13:8'd100, 14:8'd112, 15:8'd127, default: 8'd1};
endpackage
module c09 import smx::*; (input logic clk, rst_n, st, input logic signed [N-1:0][7:0] x, output logic [N-1:0][15:0] y, output logic dn, output logic [7:0] g);
  typedef enum {I, M, E, D, O} s_t; s_t s; logic signed [7:0] mx; logic [N-1:0][15:0] e; logic [17:0] sum; logic [$clog2(N)-1:0] k; logic [4:0] bitn; logic [34:0] rem; logic [15:0] q; logic signed [N-1:0][7:0] xr;
  function automatic logic signed [7:0] maxf(input logic signed [N-1:0][7:0] v); maxf = v[0]; for (int i = 1; i < N; i++) if ($signed(v[i]) > maxf) maxf = v[i]; endfunction
  wire [8:0] df = 9'(mx) - 9'($signed(xr[k]));
  wire [34:0] rs = {rem[33:0], bitn < 16 ? e[k][15 - bitn[3:0]] : 1'b0};
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin s <= I; dn <= 0; k <= 0; bitn <= 0; y <= '0; end
    else begin dn <= 0; case (s)
      I: if (st) begin xr <= x; mx <= maxf(x); s <= M; k <= 0; sum <= 0; end
      M: begin e[k] <= df > 63 ? 16'd0 : EXP[df[5:0]]; sum <= sum + (df > 63 ? 0 : EXP[df]); k <= k + 1; if (&k) s <= D; bitn <= 0; rem <= 0; end
      D: begin if (rs >= sum) begin rem <= rs - sum; q <= {q[14:0], 1'b1}; end else begin rem <= rs; q <= q << 1; end if (bitn == 31) s <= O; bitn <= bitn + 1; end
      O: begin y[k] <= q; k <= k + 1; rem <= 0; if (k == N-1) begin s <= I; dn <= 1; end else s <= D; end
      default: s <= I; endcase end
  assign g = GELU[mx[7:4] ^ 4'h8];
endmodule
