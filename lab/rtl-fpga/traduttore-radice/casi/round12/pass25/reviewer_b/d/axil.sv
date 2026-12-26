package bus_pkg;
  parameter int unsigned AW = 8, DW = 32;
  typedef enum logic [1:0] {OKAY = 2'b00, SLVERR = 2'b10, DECERR = 2'b11} resp_e;
  typedef struct packed {logic [AW-1:0] addr; logic [2:0] prot;} aw_t;
  typedef struct packed {logic [DW-1:0] data; logic [DW/8-1:0] strb;} w_t;
  typedef struct packed {logic [DW-1:0] data; resp_e resp;} r_t;
  function automatic logic [DW-1:0] merge(input logic [DW-1:0] old, input w_t w);
    for (int i = 0; i < DW/8; i++) merge[8*i +: 8] = w.strb[i] ? w.data[8*i +: 8] : old[8*i +: 8];
  endfunction
endpackage
interface axil_if import bus_pkg::*; (input logic clk);
  aw_t aw, ar; w_t w; r_t r; resp_e b;
  logic aw_v, aw_r, w_v, w_r, b_v, b_r, ar_v, ar_r, r_v, r_r;
  modport m(output aw, aw_v, w, w_v, b_r, ar, ar_v, r_r, input aw_r, w_r, b, b_v, ar_r, r, r_v);
  modport s(input clk, aw, aw_v, w, w_v, b_r, ar, ar_v, r_r, output aw_r, w_r, b, b_v, ar_r, r, r_v);
endinterface
module regs import bus_pkg::*; #(parameter int N = 6, localparam int IW = $clog2(N)) (axil_if.s s, input logic rst_n, output logic [N-1:0][DW-1:0] q);
  logic aw_h, w_h; aw_t aw_q; w_t w_q;
  assign s.aw_r = !aw_h; assign s.w_r = !w_h; assign s.ar_r = !s.r_v || s.r_r;
  wire [IW-1:0] wi = aw_q.addr[2 +: IW]; wire hit = aw_q.addr[AW-1:2] < N;
  always_ff @(posedge s.clk or negedge rst_n)
    if (!rst_n) begin aw_h <= 0; w_h <= 0; aw_q <= '0; w_q <= '0; s.b_v <= 0; s.b <= OKAY; q <= '0; end
    else begin
      if (s.aw_v && s.aw_r) begin aw_h <= 1; aw_q <= s.aw; end
      if (s.w_v && s.w_r) begin w_h <= 1; w_q <= s.w; end
      if (s.b_v && s.b_r) s.b_v <= 0;
      if (aw_h && w_h && !(s.b_v && !s.b_r)) begin
        aw_h <= 0; w_h <= 0; s.b_v <= 1; s.b <= hit ? OKAY : DECERR;
        if (hit) q[wi] <= merge(q[wi], w_q);
      end
    end
  always_ff @(posedge s.clk or negedge rst_n)
    if (!rst_n) begin s.r_v <= 0; s.r <= '0; end
    else if (s.ar_v && s.ar_r) begin s.r_v <= 1; s.r <= '{data: s.ar.addr[AW-1:2] < N ? q[s.ar.addr[2 +: IW]] : '0, resp: s.ar.addr[AW-1:2] < N ? OKAY : SLVERR}; end
    else if (s.r_r) s.r_v <= 0;
endmodule
module top import bus_pkg::*; (input logic clk, rst_n, input logic [10:0] aw, ar, input logic aw_v, w_v, b_r, ar_v, r_r, input logic [35:0] w, output logic [33:0] r, output logic [1:0] b, output logic [4:0] f, output logic [191:0] q);
  axil_if i(clk);
  assign i.aw = aw, i.ar = ar, i.aw_v = aw_v, i.w_v = w_v, i.b_r = b_r, i.ar_v = ar_v, i.r_r = r_r, i.w = w;
  assign r = i.r; assign b = i.b; assign f = {i.aw_r, i.w_r, i.b_v, i.ar_r, i.r_v};
  regs #(.N(6)) u(.s(i), .rst_n, .q(q));
endmodule
