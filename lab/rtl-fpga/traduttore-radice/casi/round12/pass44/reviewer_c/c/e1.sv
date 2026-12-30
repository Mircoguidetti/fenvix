`define FFARN(q, d, rv, ck, rn) always_ff @(posedge ck or negedge rn) if (!rn) q <= (rv); else q <= (d);
`define FFLARN(q, d, l, rv, ck, rn) always_ff @(posedge ck or negedge rn) if (!rn) q <= (rv); else if (l) q <= (d);
`define ASSERT(name, expr, ck, rn) name: assert property (@(posedge ck) disable iff (!rn) (expr)) else $error("%m failed");
`ifndef SYNTHESIS
 `define INC_ASSERT
`endif
package tc_pkg;
  localparam int unsigned NrLanes = 4; localparam int unsigned VLEN = 128; localparam int unsigned ELEN = 32;
  typedef logic [$clog2(VLEN+1)-1:0] vlen_t; typedef logic [ELEN-1:0] elen_t; typedef logic [ELEN/8-1:0] strb_t;
  typedef enum logic [1:0] {EW8, EW16, EW32} vew_e;
  typedef enum int unsigned {ALU = 0, MUL = 1, LSU = 2} fu_e;
  typedef struct packed { vew_e sew; logic [2:0] lmul; logic ta; } vtype_t;
  typedef struct packed { logic [2:0] id; fu_e fu; vtype_t vt; vlen_t vl; logic use_imm; elen_t scalar; } req_t;
  typedef struct packed { logic [2:0] id; elen_t [NrLanes-1:0] d; strb_t [NrLanes-1:0] be; } res_t;
  localparam vtype_t VT0 = '{sew: EW8, lmul: '0, ta: 1'b1};
  function automatic logic [2:0] ebytes(vew_e e); return 3'(1 << e); endfunction
  function automatic elen_t shuf(elen_t x, vew_e e); unique case (e) EW8: return {x[7:0], x[15:8], x[23:16], x[31:24]}; EW16: return {x[15:0], x[31:16]}; default: return x; endcase endfunction
endpackage
module spill #(parameter type T = logic, parameter bit Bypass = 0) (input logic clk_i, rst_ni, valid_i, output logic ready_o, input T data_i, output logic valid_o, input logic ready_i, output T data_o);
  if (Bypass) begin : gb assign valid_o = valid_i; assign ready_o = ready_i; assign data_o = data_i; end
  else begin : gs
    T a_q, b_q; logic a_full, b_full, a_fill, a_drain, b_fill, b_drain;
    `FFLARN(a_q, data_i, a_fill, '0, clk_i, rst_ni) `FFLARN(a_full, a_fill, a_fill || a_drain, '0, clk_i, rst_ni)
    `FFLARN(b_q, a_q, b_fill, '0, clk_i, rst_ni) `FFLARN(b_full, b_fill, b_fill || b_drain, '0, clk_i, rst_ni)
    assign a_fill = valid_i && ready_o; assign a_drain = a_full && !b_full; assign b_fill = a_drain && !ready_i; assign b_drain = b_full && ready_i;
    assign ready_o = !a_full || !b_full; assign valid_o = a_full | b_full; assign data_o = b_full ? b_q : a_q;
    `ifdef INC_ASSERT
    `ASSERT(stable, valid_o && !ready_i |=> valid_o && $stable(data_o), clk_i, rst_ni)
    `endif
  end
endmodule
module lane import tc_pkg::*; #(parameter int unsigned Id = 0) (input logic clk_i, rst_ni, input logic v_i, input req_t r_i, input elen_t a_i, b_i, output elen_t d_o, output strb_t be_o, output logic v_o);
  elen_t r; strb_t be; vlen_t rem; elen_t opb;
  assign opb = r_i.use_imm ? r_i.scalar : b_i;
  always_comb begin : p_be
    be = '0; rem = r_i.vl * vlen_t'(ebytes(r_i.vt.sew));
    for (int unsigned b = 0; b < ELEN/8; b++) if (Id * ELEN/8 + b < rem) be[b] = 1'b1;
  end
  always_comb begin : p_alu
    r = '0;
    unique case (r_i.fu)
      ALU: unique case (r_i.vt.sew) EW8: for (int b = 0; b < 4; b++) r[8*b +: 8] = a_i[8*b +: 8] + opb[8*b +: 8]; EW16: for (int b = 0; b < 2; b++) r[16*b +: 16] = a_i[16*b +: 16] + opb[16*b +: 16]; EW32: r = a_i + opb; default:; endcase
      MUL: r = $signed(a_i[15:0]) * $signed(opb[15:0]);
      LSU: r = shuf(a_i, r_i.vt.sew);
      default: r = 'x;
    endcase
  end
  `FFARN(v_o, v_i, 1'b0, clk_i, rst_ni) `FFLARN(d_o, r, v_i, '0, clk_i, rst_ni) `FFLARN(be_o, be, v_i, '0, clk_i, rst_ni)
endmodule
module e1 import tc_pkg::*; (input logic clk_i, rst_ni, input logic req_v, output logic req_r, input req_t req, input elen_t [NrLanes-1:0] opa, opb, output logic res_v, input logic res_r, output res_t res, output logic [7:0] occ);
  req_t rq; logic rv, rr; logic [NrLanes-1:0] lv; elen_t [NrLanes-1:0] ld; strb_t [NrLanes-1:0] lb; logic [2:0] idq; res_t rs; logic rdy;
  spill #(.T(req_t)) i_in (.clk_i, .rst_ni, .valid_i(req_v), .ready_o(req_r), .data_i(req), .valid_o(rv), .ready_i(rr), .data_o(rq));
  for (genvar l = 0; l < NrLanes; l++) begin : gl lane #(.Id(l)) i_l (.clk_i, .rst_ni, .v_i(rv & rr), .r_i(rq), .a_i(opa[l]), .b_i(opb[l]), .d_o(ld[l]), .be_o(lb[l]), .v_o(lv[l])); end
  `FFLARN(idq, rq.id, rv & rr, '0, clk_i, rst_ni)
  assign rs = '{id: idq, d: ld, be: lb}; assign rr = rdy | ~|lv;
  spill #(.T(res_t)) i_out (.clk_i, .rst_ni, .valid_i(&lv), .ready_o(rdy), .data_i(rs), .valid_o(res_v), .ready_i(res_r), .data_o(res));
  `FFARN(occ, occ + 8'(req_v && req_r) - 8'(res_v && res_r), '0, clk_i, rst_ni)
`ifdef INC_ASSERT
  initial begin : chk assert (NrLanes inside {1, 2, 4, 8}) else $fatal(1, "lanes"); end
  `ASSERT(noloss, occ < 200, clk_i, rst_ni)
  cover property (@(posedge clk_i) res_v ##1 res_v);
`endif
endmodule
