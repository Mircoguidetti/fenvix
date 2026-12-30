// CSR/bitmap sparse decoder: compact non-zeros with prefix sums, packs into fifo word, zero run-length
module sparse_dec #(parameter int N = 16, W = 8, OUT = 16) (
  input logic clk, rst, in_v, output logic in_r, input logic [N-1:0] bm, input logic [N*W-1:0] dat,
  output logic out_v, input logic out_r, output logic [OUT-1:0][W-1:0] out_d, output logic [$clog2(OUT+1)-1:0] out_n,
  output logic [$clog2(N+1)-1:0] nnz, output logic [N-1:0][W-1:0] exp_o, input logic mode, output logic [7:0] pos [4]);
  localparam int CW = $clog2(N+1);
  logic [N:0][CW-1:0] ps; logic [N-1:0][W-1:0] cp;
  always_comb begin
    ps[0] = '0; for (int i = 0; i < N; i++) ps[i+1] = ps[i] + CW'(bm[i]);
    cp = '0;
    for (int i = 0; i < N; i++) if (bm[i]) cp[ps[i][$clog2(N)-1:0]] = dat[i*W +: W];
    for (int i = 0; i < N; i++) exp_o[i] = bm[i] ? dat[ps[i]*W +: W] : '0;
  end
  assign nnz = ps[N];
  logic [2*OUT-1:0][W-1:0] buf_q, buf_d; logic [$clog2(2*OUT+1)-1:0] cnt_q, cnt_d;
  assign in_r = cnt_q <= OUT; assign out_v = cnt_q >= OUT || (mode && cnt_q != 0); assign out_d = buf_q[OUT-1:0]; assign out_n = cnt_q >= OUT ? OUT : cnt_q;
  always_comb begin
    buf_d = buf_q; cnt_d = cnt_q;
    if (out_v && out_r) begin buf_d = buf_d >> (OUT*W); cnt_d = cnt_d - out_n; end
    if (in_v && in_r) begin buf_d |= (2*OUT*W)'(cp) << (cnt_d * W); cnt_d += nnz; end
  end
  always_ff @(posedge clk) if (rst) begin cnt_q <= '0; buf_q <= '0; end else begin cnt_q <= cnt_d; buf_q <= buf_d; end
  always_comb begin : first4
    automatic int f = 0;
    pos = '{default: 8'hff};
    for (int i = 0; i < N && f < 4; i++) if (bm[i]) begin pos[f] = 8'(i); f++; end
  end
endmodule
