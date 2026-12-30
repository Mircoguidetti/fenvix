// activation: piecewise linear softmax/exp/gelu table loaded at start by function, interpolation, normaliser with divider
module exp_lut #(parameter int N = 32, W = 16) (input logic clk, input logic [$clog2(N)-1:0] a0, a1, output logic [W-1:0] q0, q1);
  logic [W-1:0] rom [N];
  function automatic logic [W-1:0] ex(int i); logic [47:0] t; t = 48'd65535; for (int k = 0; k < i; k++) t = (t * 48'd59000) >> 16; return t[W-1:0]; endfunction
  initial for (int i = 0; i < N; i++) rom[i] = ex(i);
  always_ff @(posedge clk) begin q0 <= rom[a0]; q1 <= rom[a1]; end
endmodule
module divu #(parameter int W = 24) (input logic clk, rst_n, st, input logic [W-1:0] n, input logic [W-1:0] d, output logic [W-1:0] q, output logic rdy, dne);
  logic [W-1:0] r, dq; logic [$clog2(W):0] c; logic [W:0] sub; logic [W-1:0] rn;
  assign rn = {r[W-2:0], q[W-1]}; assign sub = {1'b0, rn} - {1'b0, dq}; assign rdy = c == 0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= '0; dne <= 0; r <= '0; q <= '0; dq <= '0; end else begin dne <= c == 1;
    if (rdy) begin if (st) begin c <= W; q <= n; dq <= d; r <= '0; end end
    else begin c <= c - 1'b1; q <= {q[W-2:0], ~sub[W]}; r <= sub[W] ? rn : sub[W-1:0]; end end
endmodule
module b2 #(parameter int L = 4) (input logic clk, rst_n, vi, input logic signed [7:0] x [L], output logic ri, vo, input logic ro, output logic [15:0] p [L], output logic [7:0] am);
  typedef enum {IDLE, MAXS, LOOK, LK2, SUM, DIVS, DIVW, OUT} s_t; s_t s;
  logic signed [7:0] xr [L]; logic signed [7:0] mx; logic [$clog2(L)-1:0] i, best; logic [23:0] sm; logic [15:0] e [L]; logic [8:0] df; logic [15:0] q0, q1; logic [15:0] itp; logic [23:0] dq; logic drdy, dd;
  assign df = 9'(mx) - 9'(xr[i]);
  exp_lut u_l (.clk, .a0(df[8] | (|df[7:7]) ? 5'd31 : df[6:2]), .a1(df > 9'd123 ? 5'd31 : df[6:2] + 5'd1), .q0, .q1);
  logic [1:0] fr; always_ff @(posedge clk) fr <= df[1:0];
  assign itp = 16'((18'(q0) * (18'd4 - 18'(fr)) + 18'(q1) * 18'(fr)) >> 2);
  divu u_d (.clk, .rst_n, .st(s == DIVS), .n({e[i][15:0], 8'h0}), .d({8'h0, sm[23:8]}), .q(dq), .rdy(drdy), .dne(dd));
  assign ri = s == IDLE; assign vo = s == OUT;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin s <= IDLE; i <= '0; mx <= '0; sm <= '0; best <= '0; am <= '0; foreach (xr[k]) xr[k] <= '0; foreach (e[k]) begin e[k] <= '0; p[k] <= '0; end end
    else case (s)
      IDLE: if (vi) begin xr <= x; mx <= -8'sd128; i <= '0; s <= MAXS; sm <= '0; end
      MAXS: begin if (xr[i] > mx || i == 0) begin mx <= xr[i]; best <= i; end i <= i + 1'b1; if (i == L-1) s <= LOOK; end
      LOOK: s <= LK2;
      LK2: begin e[i] <= itp; sm <= sm + 24'(itp); i <= i + 1'b1; s <= (&i) ? SUM : LOOK; end
      SUM: s <= DIVS;
      DIVS: if (drdy) s <= DIVW;
      DIVW: if (dd) begin p[i] <= dq > 24'hffff ? 16'hffff : dq[15:0]; i <= i + 1'b1; s <= i == L-1 ? OUT : DIVS; end
      OUT: if (ro) begin s <= IDLE; am <= 8'(best); end
      default: s <= IDLE;
    endcase end
endmodule
