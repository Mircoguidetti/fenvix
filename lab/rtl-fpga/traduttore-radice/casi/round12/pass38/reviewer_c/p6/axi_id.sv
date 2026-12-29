package axi_pkg; typedef logic [1:0] resp_t; typedef enum logic [1:0] {FIXED=0, INCR=1, WRAP=2} burst_t; localparam resp_t OKAY='0, SLVERR=2;
 typedef struct packed { logic [3:0] id; logic [31:0] addr; logic [7:0] len; logic [2:0] size; burst_t burst; } ar_t; typedef struct packed { logic [3:0] id; logic [63:0] data; resp_t resp; logic last; } r_t;
 function automatic logic [31:0] beat_addr(ar_t a, logic [7:0] i); logic [31:0] nb = 32'd1 << a.size; logic [31:0] al = a.addr & ~(nb - 1); logic [31:0] cs = nb * (32'(a.len) + 1); logic [31:0] wb = (a.addr / cs) * cs;
  case (a.burst) FIXED: return a.addr; INCR: return (i == 0) ? a.addr : al + i * nb; WRAP: begin logic [31:0] n; n = al + i * nb; return n >= wb + cs ? n - cs : n; end default: return a.addr; endcase endfunction endpackage
module axi_id import axi_pkg::*; (input logic clk, rst_n, input ar_t ar, input logic ar_v, output logic ar_r, output r_t r, output logic r_v, input logic r_r, output logic [31:0] a_dbg);
  ar_t q; logic [7:0] i; logic b; logic [63:0] m [16]; wire [31:0] ad = beat_addr(q, i); assign a_dbg = ad;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b <= 0; i <= 0; q <= '0; end else if (!b) begin if (ar_v) begin q <= ar; q.len <= ar.len & 8'h0f; b <= 1; i <= 0; end end else if (r_r) begin i <= i + 1; if (i == q.len) b <= 0; end
  always_ff @(posedge clk) if (ar_v & ar_r) m[ar.id] <= {ar.addr, ~ar.addr};
  assign ar_r = !b; assign r_v = b; assign r = '{id: q.id, data: m[ad[6:3]] , resp: ad[31:12] != 0 ? SLVERR : OKAY, last: i == q.len};
endmodule
