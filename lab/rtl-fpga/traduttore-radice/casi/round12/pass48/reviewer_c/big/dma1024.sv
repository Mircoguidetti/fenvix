package d_pkg; typedef struct packed { logic [31:0] src, dst; logic [15:0] len, sstr, dstr, rows; logic irq; } desc_t; typedef enum logic [2:0] {IDLE, FETCH, AR, DATA, NEXT, FLUSH, DONE} st_e; endpackage
interface axis #(parameter W = 512); logic valid, ready, last; logic [W-1:0] data; logic [W/8-1:0] keep; modport m (output valid, last, data, keep, input ready); modport s (input valid, last, data, keep, output ready); endinterface
module realign #(parameter W = 512, B = W/8, S = $clog2(B)) (input logic clk, rst_n, input logic [S-1:0] off, axis.s i, axis.m o);
  logic [2*W-1:0] sh; logic [2*B-1:0] ks; logic [W-1:0] hold; logic [B-1:0] hk; logic pend, plast;
  assign sh = {{W{1'b0}}, i.data} << {off, 3'b0}; assign ks = {{B{1'b0}}, i.keep} << off;
  assign i.ready = !pend && (!o.valid || o.ready);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin o.valid <= 0; o.last <= 0; o.data <= '0; o.keep <= '0; hold <= '0; hk <= '0; pend <= 0; end
    else if (!o.valid || o.ready) begin
      o.valid <= 1'b0;
      if (pend) begin o.valid <= 1; o.data <= hold; o.keep <= hk; o.last <= 1; pend <= 0; hk <= '0; hold <= '0; end
      else if (i.valid) begin o.valid <= 1; o.data <= sh[W-1:0] | hold; o.keep <= ks[B-1:0] | hk; hold <= i.last && ks[2*B-1:B] == 0 ? '0 : sh[2*W-1:W]; hk <= ks[2*B-1:B]; o.last <= i.last && ks[2*B-1:B] == 0; pend <= i.last && ks[2*B-1:B] != 0; end
    end
endmodule
module t import d_pkg::*; #(parameter W = 1024, B = W/8, S = $clog2(B)) (input logic clk, rst_n, input logic dv, input desc_t d, output logic drdy, output logic arv, input logic arr, output logic [31:0] ara, output logic [7:0] arl, input logic rv, rl, input logic [W-1:0] rd, output logic rr, output logic wv, wl, input logic wr, output logic [W-1:0] wd, output logic [B-1:0] wk, output logic irq, output st_e sta);
  st_e st, nx; desc_t c; logic [15:0] row; logic [31:0] src; logic [12:0] room; logic [15:0] left; axis #(W) a (), b (); logic [15:0] beats;
  assign beats = 16'((32'(c.len) + 32'(src[S-1:0]) + B - 1) / B), arl = beats > 256 ? 8'd255 : 8'(beats - 1'b1), ara = src & ~32'(B-1), sta = st;
  always_comb begin nx = st; arv = 1'b0; drdy = 1'b0; unique0 case (st) IDLE: begin drdy = 1'b1; if (dv) nx = FETCH; end FETCH: nx = c.len == 0 || c.rows == 0 ? DONE : AR; AR: begin arv = 1'b1; if (arr) nx = DATA; end DATA: if (rv && rr && rl) nx = NEXT; NEXT: nx = row + 1 < c.rows ? AR : FLUSH; FLUSH: if (!b.valid) nx = DONE; DONE: nx = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= IDLE; c <= '0; row <= '0; src <= '0; irq <= 0; end else begin st <= nx; irq <= st == DONE & c.irq; if (st == IDLE && dv) begin c <= d; src <= d.src; row <= '0; end if (st == NEXT) begin row <= row + 1'b1; src <= src + {{16{c.sstr[15]}}, c.sstr}; end end
  assign a.valid = rv && st == DATA, a.last = rl, a.data = rd, rr = a.ready && st == DATA; always_comb for (int i = 0; i < B; i++) a.keep[i] = rl ? i <= ((32'(src[S-1:0]) + c.len - 1) % B) : 1'b1;
  realign #(W) u (.clk, .rst_n, .off(c.dst[S-1:0]), .i(a), .o(b)); assign wv = b.valid, wl = b.last, wd = b.data, wk = b.keep, b.ready = wr;
endmodule
