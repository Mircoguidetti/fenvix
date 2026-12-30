// crossbar + mesh/ring reduction with parametrised types, generate if/case, defparam-free, old style mixes, HBM-ish refresh arbiter, LFSR/CRC
module fifo_ft #(parameter type T = logic, parameter int unsigned DEPTH = 4, parameter bit FT = 1, localparam int unsigned AW = DEPTH > 1 ? $clog2(DEPTH) : 1) (input logic clk_i, rst_ni, flush_i, input T d_i, input logic v_i, output logic r_o, output T d_o, output logic v_o, input logic r_i, output logic [AW:0] usage_o);
  T [DEPTH-1:0] mem_d, mem_q; logic [AW-1:0] rd_d, rd_q, wr_d, wr_q; logic [AW:0] st_d, st_q;
  assign r_o = st_q != DEPTH; assign v_o = st_q != 0 || (FT && v_i); assign usage_o = st_q;
  always_comb begin rd_d = rd_q; wr_d = wr_q; st_d = st_q; mem_d = mem_q; d_o = mem_q[rd_q];
    if (v_i && r_o) begin mem_d[wr_q] = d_i; wr_d = wr_q == AW'(DEPTH-1) ? '0 : wr_q + 1; st_d = st_q + 1; end
    if (r_i && v_o) begin rd_d = rd_q == AW'(DEPTH-1) ? '0 : rd_q + 1; st_d = st_q - 1; end
    if (v_i && r_o && r_i && v_o) st_d = st_q;
    if (FT && st_q == 0 && v_i) begin d_o = d_i; if (r_i) begin st_d = st_q; rd_d = rd_q; wr_d = wr_q; end end
    if (flush_i) begin rd_d = '0; wr_d = '0; st_d = '0; end end
  always_ff @(posedge clk_i or negedge rst_ni) if (~rst_ni) begin rd_q <= '0; wr_q <= '0; st_q <= '0; mem_q <= '0; end else begin rd_q <= rd_d; wr_q <= wr_d; st_q <= st_d; mem_q <= mem_d; end
endmodule
module crc #(parameter int W = 16, D = 8, parameter logic [W-1:0] P = 16'h1021) (input logic [W-1:0] c, input logic [D-1:0] d, output logic [W-1:0] n);
  function automatic logic [W-1:0] nx(input logic [W-1:0] cc, input logic [D-1:0] dd); nx = cc; for (int i = D-1; i >= 0; i--) nx = {nx[W-2:0], 1'b0} ^ ({W{nx[W-1] ^ dd[i]}} & P); endfunction
  assign n = nx(c, d); endmodule
module c4 #(parameter int unsigned NI = 4, NO = 3) (input logic clk, rst_n, flush, input logic [NI-1:0] vi, output logic [NI-1:0] ri, input logic [NI-1:0][15:0] di, input logic [NI-1:0][1:0] dst, output logic [NO-1:0] vo, input logic [NO-1:0] ro, output logic [NO-1:0][17:0] do_, output logic [NO-1:0][15:0] crcq, output logic [15:0] lf, output logic refr);
  typedef struct packed {logic [1:0] src; logic [15:0] d;} pkt_t; pkt_t [NI-1:0] pi; logic [NI-1:0][NO-1:0] rq; logic [NO-1:0][NI-1:0] gn, rqt; logic [NO-1:0] rdy;
  for (genvar i = 0; i < NI; i++) begin : gi assign pi[i] = '{src: 2'(i), d: di[i]}; always_comb begin rq[i] = '0; if (vi[i] && dst[i] < NO) rq[i][dst[i]] = 1'b1; end 
    always_comb begin ri[i] = dst[i] >= NO; for (int o = 0; o < NO; o++) ri[i] |= gn[o][i] & rdy[o]; end end
  for (genvar o = 0; o < NO; o++) begin : go
    logic [1:0] pr; pkt_t sel; for (genvar i = 0; i < NI; i++) assign rqt[o][i] = rq[i][o];
    case (o) 0: begin : fix always_comb begin gn[o] = '0; for (int i = NI-1; i >= 0; i--) if (rqt[o][i]) gn[o] = NI'(1) << i; end assign pr = '0; end
      default: begin : rrb always_comb begin gn[o] = '0; for (int i = 0; i < NI; i++) begin logic [1:0] k; k = pr + 2'(i); if (rqt[o][k]) begin gn[o][k] = 1; break; end end end
         always_ff @(posedge clk or negedge rst_n) if (!rst_n) pr <= '0; else if (|gn[o] && rdy[o]) for (int i = 0; i < NI; i++) if (gn[o][i]) pr <= 2'(i + 1); end endcase
    always_comb begin sel = '0; for (int i = 0; i < NI; i++) sel |= {18{gn[o][i]}} & pi[i]; end
    fifo_ft #(.T(pkt_t), .DEPTH(o + 2), .FT(o == 1)) u_f (.clk_i(clk), .rst_ni(rst_n), .flush_i(flush), .d_i(sel), .v_i(|gn[o]), .r_o(rdy[o]), .d_o(do_[o]), .v_o(vo[o]), .r_i(ro[o]), .usage_o());
    logic [15:0] cn; crc #(.D(18)) u_c (.c(crcq[o]), .d(do_[o]), .n(cn)); always_ff @(posedge clk or negedge rst_n) if (!rst_n) crcq[o] <= '1; else if (vo[o] && ro[o]) crcq[o] <= cn;
  end
  logic [9:0] rc; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin lf <= 16'hACE1; rc <= 10'd779; refr <= 0; end else begin lf <= {lf[14:0], lf[15] ^ lf[13] ^ lf[12] ^ lf[10]}; rc <= rc == 0 ? 10'd779 : rc - 1; refr <= rc < 10'd3 | refr & ~&ro; end
endmodule
