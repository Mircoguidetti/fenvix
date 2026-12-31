package c_pkg; localparam int NT = 64; typedef struct packed { logic en; logic [2:0] md; logic [11:0] len; logic [31:0] base; logic [15:0] str; } ch_t; typedef struct packed { ch_t [NT-1:0] ch; logic [31:0] ctl, ien, ist; logic [7:0][31:0] pmu; } csr_t; endpackage
module t import c_pkg::*; (input logic clk, rst_n, w, input logic [11:0] a, input logic [31:0] d, input logic [3:0] be, input logic [NT-1:0] done, input logic [7:0] ev, output logic [31:0] q, output csr_t c, output logic irq);
  csr_t r, n; logic [31:0] bm, rd; assign bm = {{8{be[3]}}, {8{be[2]}}, {8{be[1]}}, {8{be[0]}}};
  function automatic logic [31:0] mrg(input logic [31:0] o, i, m); return (o & ~m) | (i & m); endfunction
  always_comb begin n = r; if (w) unique casez (a) 12'h000: n.ctl = mrg(r.ctl, d, bm); 12'h004: n.ien = mrg(r.ien, d, bm); 12'h008: n.ist = r.ist & ~(d & bm);
      12'b0001_????_????: begin automatic int i = a[7:2]; {n.ch[i].en, n.ch[i].md, n.ch[i].len} = 16'(mrg(32'({r.ch[i].en, r.ch[i].md, r.ch[i].len}), d, bm)); end 12'b0010_????_????: n.ch[a[7:2]].base = mrg(r.ch[a[7:2]].base, d, bm); 12'b0011_????_????: n.ch[a[7:2]].str = 16'(mrg({16'b0, r.ch[a[7:2]].str}, d, bm)); default: ; endcase
    for (int i = 0; i < NT; i++) if (done[i]) begin n.ch[i].en = 1'b0; n.ist[i % 32] = 1'b1; end for (int i = 0; i < 8; i++) if (ev[i] && r.ctl[i]) n.pmu[i] = r.pmu[i] + 1; end
  always_comb begin rd = '0; case (a[11:8]) 0: case (a[7:0]) 0: rd = r.ctl; 4: rd = r.ien; 8: rd = r.ist; default: if (a[7:5] == 1) rd = r.pmu[a[4:2]]; endcase 1: rd = 32'({r.ch[a[7:2]].en, r.ch[a[7:2]].md, r.ch[a[7:2]].len}); 2: rd = r.ch[a[7:2]].base; 3: rd = 32'(r.ch[a[7:2]].str); default: rd = 32'hdeadbeef; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r <= '0; q <= '0; irq <= 0; end else begin r <= n; q <= rd; irq <= |(r.ist & r.ien); end assign c = r;
endmodule
