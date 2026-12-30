package qp; typedef struct packed { logic signed [31:0] mult; logic [5:0] shift; logic signed [8:0] zp; logic signed [7:0] lo, hi; logic per_ch; } prm_t;
  typedef union packed { logic [63:0] raw; struct packed { logic [31:0] hi, lo; } w; } u64_t;
  function automatic logic signed [31:0] srdhm(logic signed [31:0] a, b);
    logic signed [63:0] p; logic signed [31:0] nudge;
    if (a == b && a == 32'sh80000000) return 32'sh7fffffff;
    p = a * b; nudge = p >= 0 ? 32'sd1 << 30 : 32'sd1 - (32'sd1 << 30);
    return 32'((p + nudge) / 64'sd2147483648);
  endfunction
  function automatic logic signed [31:0] rdbp(logic signed [31:0] x, logic [4:0] e);
    logic signed [31:0] mask, rem, thr; mask = (32'sd1 << e) - 1; rem = x & mask; thr = (mask >>> 1) + (x < 0 ? 1 : 0); return (x >>> e) + (rem > thr ? 1 : 0);
  endfunction
endpackage
module c11 import qp::*; #(parameter N = 8) (input logic clk, rst_n, psel, penable, pwrite, input logic [7:0] paddr, input logic [31:0] pwdata, input logic [3:0] pstrb, output logic [31:0] prdata, output logic pready, input logic iv, input logic [2:0] ch, input logic signed [N-1:0][31:0] x, output logic ov, output logic signed [N-1:0][7:0] y, y2);
  u64_t cfg [8]; prm_t p, pq; logic signed [N-1:0][31:0] xq, a; logic [1:0] v;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) cfg <= '{default: '0}; else if (psel && penable && pwrite && paddr[7:6] == 0) for (int b = 0; b < 4; b++) if (pstrb[b]) cfg[paddr[5:3]].raw[{paddr[2], 2'(b), 3'b0} +: 8] <= pwdata[8*b +: 8];
  assign prdata = paddr[2] ? cfg[paddr[5:3]].w.hi : cfg[paddr[5:3]].w.lo, pready = 1'b1;
  assign p = prm_t'(cfg[ch].raw);
  always_ff @(posedge clk) if (iv) begin pq <= p; xq <= x; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {ov, v} <= '0; else {ov, v} <= {v, iv};
  prm_t pr; 
  for (genvar i = 0; i < N; i++) begin : g
    logic signed [31:0] t; logic signed [63:0] w; logic signed [31:0] u;
    always_ff @(posedge clk) begin a[i] <= srdhm($signed(xq[i]), pq.mult); w <= (64'($signed(xq[i])) * pq.mult + (64'sd1 <<< (pq.shift - 6'd1))) >>> pq.shift; end
    assign t = rdbp($signed(a[i]), pr.shift[4:0]) + pr.zp; assign u = w[31:0] + 32'(pr.zp);
    always_ff @(posedge clk) begin y[i] <= t < pr.lo ? pr.lo : t > pr.hi ? pr.hi : t[7:0]; y2[i] <= u < -128 ? -8'sd128 : u > 127 ? 8'sd127 : u[7:0]; end
  end
  always_ff @(posedge clk) pr <= pq;
endmodule
