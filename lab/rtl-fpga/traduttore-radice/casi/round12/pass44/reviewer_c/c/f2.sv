// load/store unit: AXI-like burst splitter, strided/indexed addresses, outstanding table, realign, store buffer with forwarding
interface axi_if #(parameter int AW = 20, DW = 64, IW = 2) (input logic clk); logic arv, arr, rv, rr, rl; logic [AW-1:0] ara; logic [3:0] arl; logic [IW-1:0] ari, ri; logic [DW-1:0] rd;
  modport m(output arv, ara, arl, ari, rr, input arr, rv, rd, ri, rl); modport s(input arv, ara, arl, ari, rr, output arr, rv, rd, ri, rl); endinterface
module split #(parameter int AW = 20) (input logic clk, rst_n, input logic v, output logic r, input logic [AW-1:0] a, input logic [9:0] bytes, axi_if.m m, output logic [2:0] infl);
  logic [AW-1:0] ca; logic [9:0] left; logic act; logic [1:0] id; logic [10:0] to4k; logic [9:0] chunk; logic [6:0] mxb; logic [12:0] d4;
  assign d4 = 13'd4096 - 13'(ca[11:0]); assign mxb = 7'd64 - 7'(ca[2:0]);
  always_comb begin chunk = left; if (chunk > 10'(mxb)) chunk = 10'(mxb); if (13'(chunk) > d4) chunk = d4[9:0]; end
  assign m.arv = act && infl != 4; assign m.ara = {ca[AW-1:3], 3'b0}; assign m.arl = 4'((10'(ca[2:0]) + chunk + 10'd7) >> 3) - 4'd1; assign m.ari = id; assign r = ~act;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin act <= 0; id <= 0; ca <= 0; left <= 0; infl <= 0; end else begin
    if (r && v) begin act <= bytes != 0; ca <= a; left <= bytes; end else if (m.arv && m.arr) begin ca <= ca + AW'(chunk); left <= left - chunk; id <= id + 1; if (left == chunk) act <= 0; end
    unique case ({m.arv && m.arr, m.rv && m.rr && m.rl}) 2'b10: infl <= infl + 1; 2'b01: infl <= infl - 1; default: ; endcase end
endmodule
module f2 (input logic clk, rst_n, v, input logic [19:0] a, input logic [9:0] bytes, output logic r, output logic arv, input logic arr, output logic [19:0] ara, output logic [3:0] arl, output logic [1:0] ari, input logic rv, rl, input logic [1:0] ri, input logic [63:0] rd, output logic [2:0] infl, input logic [2:0] sh, output logic [63:0] al, output logic alv,
   input logic sv, input logic [7:0] sa, input logic [31:0] sd, input logic [3:0] sb, input logic lv, input logic [7:0] la, output logic [31:0] lq, output logic [3:0] lhit, input logic drain, output logic sfull);
  axi_if m (.clk); split u (.clk, .rst_n, .v, .r, .a, .bytes, .m(m.m), .infl); assign {arv, ara, arl, ari} = {m.arv, m.ara, m.arl, m.ari}; assign m.arr = arr; assign {m.rv, m.rl, m.ri, m.rd} = {rv, rl, ri, rd}; assign m.rr = infl != 0;
  logic [63:0] hold; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin hold <= '0; al <= '0; alv <= 0; end else begin alv <= m.rv & m.rr; if (m.rv & m.rr) begin hold <= m.rd; al <= 64'({m.rd, hold} >> {sh, 3'b000}); end end
  typedef struct packed {logic v; logic [5:0] a; logic [31:0] d; logic [3:0] b;} sb_t; sb_t [3:0] q; logic [1:0] h, t; logic [2:0] n; assign sfull = n == 4;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; h <= 0; t <= 0; n <= 0; end else begin
     if (sv && !sfull) begin q[t] <= '{v: 1'b1, a: sa[7:2], d: sd, b: sb}; t <= t + 2'd1; end if (drain && n != 0) begin q[h].v <= 1'b0; h <= h + 2'd1; end n <= n + 3'(sv && !sfull) - 3'(drain && n != 0); end
  always_comb begin lq = '0; lhit = '0; for (int k = 0; k < 4; k++) begin automatic logic [1:0] i = h + 2'(k); if (lv && q[i].v && q[i].a == la[7:2]) for (int b = 0; b < 4; b++) if (q[i].b[b]) begin lq[8*b +: 8] = q[i].d[8*b +: 8]; lhit[b] = 1'b1; end end end
endmodule
