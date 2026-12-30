// softmax: exp table by function constant, piecewise, normalise by reciprocal
package sm; 
 function automatic logic [15:0] exp_q(input int i); longint t, s; t = 1 << 24; s = 1 << 24;
   for (int k = 1; k < 12; k++) begin t = -(t * i) / (k * 32); s += t; end return s < 0 ? 16'd0 : s > 65535 * 256 ? 16'hffff : 16'(s >>> 9); endfunction
 typedef logic [15:0] tab_t [64];
 function automatic tab_t mk(); for (int i = 0; i < 64; i++) mk[i] = exp_q(i); endfunction
 localparam tab_t EXP = mk();
endpackage
module b01 import sm::*; #(parameter int N = 32) (input logic clk, rst_n, input logic start, input logic signed [N-1:0][7:0] x, output logic done, output logic [N-1:0][15:0] y, output logic [21:0] sum_o);
  typedef enum logic [2:0] {IDLE, MAX, LOOK, SUM, DIV, FIN} st_e; st_e st, nx; logic signed [7:0] mx; logic [N-1:0][15:0] e; logic [21:0] sum; logic [$clog2(N)-1:0] k; logic [4:0] dc; logic [37:0] rem; logic [16:0] rcp;
  function automatic logic signed [7:0] vmax(input logic signed [N-1:0][7:0] v); 
    logic signed [7:0] t [2*N]; for (int i = 0; i < N; i++) t[N+i] = v[i]; for (int i = N-1; i > 0; i--) t[i] = t[2*i] > t[2*i+1] ? t[2*i] : t[2*i+1]; return t[1]; endfunction
  always_comb begin nx = st; unique case (st) IDLE: if (start) nx = MAX; MAX: nx = LOOK; LOOK: nx = SUM; SUM: if (k == N-1) nx = DIV; DIV: if (dc == 16) nx = FIN; FIN: nx = IDLE; default: nx = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= IDLE; k <= 0; dc <= 0; sum <= 0; end else begin st <= nx;
    case (st) IDLE: begin sum <= 0; k <= 0; dc <= 0; end
      MAX: mx <= vmax(x);
      LOOK: for (int i = 0; i < N; i++) begin automatic logic [8:0] d = 9'(mx) - 9'($signed(x[i])); e[i] <= d[8:6] != 0 ? '0 : EXP[d[5:0]]; end
      SUM: begin sum <= sum + e[k]; k <= k + 1'b1; rem <= 38'd1 << 37 >> 5; rcp <= 0; end
      DIV: begin dc <= dc + 1; if (rem[37:16] >= sum) begin rem <= {rem[37:16] - sum, rem[15:0]} << 1; rcp <= {rcp[15:0], 1'b1}; end else begin rem <= rem << 1; rcp <= rcp << 1; end end
      FIN: for (int i = 0; i < N; i++) y[i] <= 16'((33'(e[i]) * rcp) >> 16);
      default: ; endcase end
  assign done = st == IDLE; assign sum_o = sum;
endmodule
