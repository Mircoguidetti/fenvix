// asynchronous FIFO with parametric pointers in gray, wide payload, almost full, two unrelated clocks, first word fall through with a skid
module afifo #(parameter int W = 512, D = 8) (input logic wc, wr, rc, rr, input logic wv, input logic [W-1:0] wd, output logic wrdy, afull, output logic rv, output logic [W-1:0] rd, input logic rrdy);
  localparam int A = $clog2(D); typedef logic [A:0] ptr_t;
  function automatic ptr_t b2g(input ptr_t b); return b ^ (b >> 1); endfunction
  function automatic ptr_t g2b(input ptr_t g); for (int i = 0; i <= A; i++) g2b[i] = ^(g >> i); endfunction
  logic [W-1:0] m [D]; ptr_t wb, wg, rb, rg; ptr_t [1:0] ws, rs; ptr_t wl, rl; logic e, take;
  assign wl = wb - g2b(ws[1]), wrdy = wl < ptr_t'(D), afull = wl >= ptr_t'(D - 2);
  always_ff @(posedge wc) if (wv && wrdy) m[wb[A-1:0]] <= wd;
  always_ff @(posedge wc or negedge wr) if (!wr) begin wb <= '0; wg <= '0; ws <= '0; end else begin ws <= {ws[0], rg}; if (wv && wrdy) begin wb <= wb + 1'b1; wg <= b2g(wb + 1'b1); end end
  assign e = rs[1] == rg; assign take = !e && (!rv || rrdy);
  always_ff @(posedge rc or negedge rr) if (!rr) begin rb <= '0; rg <= '0; rs <= '0; rv <= 0; end else begin rs <= {rs[0], wg}; if (take) begin rb <= rb + 1'b1; rg <= b2g(rb + 1'b1); rv <= 1; end else if (rrdy) rv <= 0; end
  always_ff @(posedge rc) if (take) rd <= m[rb[A-1:0]];
endmodule
module b04 (input logic ca, cb, rst_n, input logic v, input logic [511:0] d, output logic r, af, output logic ov, output logic [511:0] q, input logic ordy, output logic [31:0] cs);
  logic mv, mr; logic [511:0] md; logic [15:0][31:0] w; logic [31:0] x;
  afifo a (.wc(ca), .wr(rst_n), .rc(cb), .rr(rst_n), .wv(v), .wd(d), .wrdy(r), .afull(af), .rv(mv), .rd(md), .rrdy(mr));
  assign w = md; always_comb begin x = '1; foreach (w[i]) x = {x[30:0], x[31]} ^ w[i]; end
  always_ff @(posedge cb or negedge rst_n) if (!rst_n) cs <= '0; else if (mv && mr) cs <= cs ^ x;
  afifo #(.D(4)) b (.wc(cb), .wr(rst_n), .rc(ca), .rr(rst_n), .wv(mv), .wd({md[255:0], md[511:256]} ^ {16{x}}), .wrdy(mr), .afull(), .rv(ov), .rd(q), .rrdy(ordy));
endmodule
