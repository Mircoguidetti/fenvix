// PULP-like common cells with type parameters
module fifo_v3 #(parameter bit FALL_THROUGH = 1'b0, parameter int unsigned DATA_WIDTH = 32, parameter int unsigned DEPTH = 8, parameter type dtype = logic [DATA_WIDTH-1:0], parameter int unsigned ADDR_DEPTH = (DEPTH > 1) ? $clog2(DEPTH) : 1)(
  input logic clk_i, rst_ni, flush_i, testmode_i, output logic full_o, empty_o, output logic [ADDR_DEPTH-1:0] usage_o, input dtype data_i, input logic push_i, output dtype data_o, input logic pop_i);
  localparam int unsigned FifoDepth = (DEPTH > 0) ? DEPTH : 1;
  logic gate_clock;
  logic [ADDR_DEPTH-1:0] read_pointer_n, read_pointer_q, write_pointer_n, write_pointer_q;
  logic [ADDR_DEPTH:0] status_cnt_n, status_cnt_q;
  dtype [FifoDepth-1:0] mem_n, mem_q;
  assign usage_o = status_cnt_q[ADDR_DEPTH-1:0];
  if (DEPTH == 0) begin : gen_pass_through
    assign empty_o = ~push_i; assign full_o = ~pop_i;
  end else begin : gen_fifo
    assign full_o = (status_cnt_q == FifoDepth[ADDR_DEPTH:0]);
    assign empty_o = (status_cnt_q == 0) & ~(FALL_THROUGH & push_i);
  end
  always_comb begin : read_write_comb
    read_pointer_n = read_pointer_q; write_pointer_n = write_pointer_q; status_cnt_n = status_cnt_q;
    data_o = (DEPTH == 0) ? data_i : mem_q[read_pointer_q];
    mem_n = mem_q; gate_clock = 1'b1;
    if (push_i && ~full_o) begin
      mem_n[write_pointer_q] = data_i; gate_clock = 1'b0;
      if (write_pointer_q == FifoDepth[ADDR_DEPTH-1:0] - 1) write_pointer_n = '0; else write_pointer_n = write_pointer_q + 1;
      status_cnt_n = status_cnt_q + 1;
    end
    if (pop_i && ~empty_o) begin
      if (read_pointer_n == FifoDepth[ADDR_DEPTH-1:0] - 1) read_pointer_n = '0; else read_pointer_n = read_pointer_q + 1;
      status_cnt_n = status_cnt_q - 1;
    end
    if (push_i && pop_i && ~full_o && ~empty_o) status_cnt_n = status_cnt_q;
    if (FALL_THROUGH && (status_cnt_q == 0) && push_i) begin
      data_o = data_i;
      if (pop_i) begin status_cnt_n = status_cnt_q; read_pointer_n = read_pointer_q; write_pointer_n = write_pointer_q; end
    end
  end
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (~rst_ni) begin read_pointer_q <= '0; write_pointer_q <= '0; status_cnt_q <= '0; end
    else if (flush_i) begin read_pointer_q <= '0; write_pointer_q <= '0; status_cnt_q <= '0; end
    else begin read_pointer_q <= read_pointer_n; write_pointer_q <= write_pointer_n; status_cnt_q <= status_cnt_n; end
  end
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (~rst_ni) mem_q <= {FifoDepth{dtype'('0)}};
    else if (!gate_clock) mem_q <= mem_n;
  end
endmodule
module rr_arb_tree #(parameter int unsigned NumIn = 64, parameter int unsigned DataWidth = 32, parameter type DataType = logic [DataWidth-1:0], parameter bit ExtPrio = 1'b0, AxiVldRdy = 1'b0, LockIn = 1'b0, FairArb = 1'b1,
  parameter int unsigned IdxWidth = (NumIn > 32'd1) ? unsigned'($clog2(NumIn)) : 32'd1, parameter type idx_t = logic [IdxWidth-1:0])(
  input logic clk_i, rst_ni, flush_i, input idx_t rr_i, input logic [NumIn-1:0] req_i, output logic [NumIn-1:0] gnt_o, input DataType [NumIn-1:0] data_i, output logic req_o, input logic gnt_i, output DataType data_o, output idx_t idx_o);
  localparam int unsigned NumLevels = unsigned'($clog2(NumIn));
  idx_t [2**NumLevels-2:0] index_nodes; DataType [2**NumLevels-2:0] data_nodes; logic [2**NumLevels-2:0] gnt_nodes, req_nodes;
  idx_t rr_q; logic [NumIn-1:0] req_d;
  assign req_o = req_nodes[0]; assign data_o = data_nodes[0]; assign idx_o = index_nodes[0];
  if (ExtPrio) begin : gen_ext_rr assign rr_q = rr_i; assign req_d = req_i; end
  else begin : gen_int_rr
    idx_t rr_d;
    if (LockIn) begin : gen_lock
      logic lock_d, lock_q; logic [NumIn-1:0] req_q;
      assign lock_d = req_o & ~gnt_i; assign req_d = (lock_q) ? req_q : req_i;
      always_ff @(posedge clk_i or negedge rst_ni) begin : p_lock_reg if (!rst_ni) lock_q <= '0; else if (flush_i) lock_q <= '0; else lock_q <= lock_d; end
      always_ff @(posedge clk_i or negedge rst_ni) begin : p_req_regs if (!rst_ni) req_q <= '0; else if (flush_i) req_q <= '0; else req_q <= req_d; end
    end else begin : gen_no_lock assign req_d = req_i; end
    if (FairArb) begin : gen_fair_arb
      logic [NumIn-1:0] upper_mask, lower_mask; idx_t upper_idx, lower_idx, next_idx; logic upper_empty, lower_empty;
      for (genvar i = 0; i < NumIn; i++) begin : gen_mask
        assign upper_mask[i] = (i > rr_q) ? req_d[i] : 1'b0; assign lower_mask[i] = (i <= rr_q) ? req_d[i] : 1'b0;
      end
      lzc #(.WIDTH(NumIn), .MODE(1'b0)) i_lzc_upper(.in_i(upper_mask), .cnt_o(upper_idx), .empty_o(upper_empty));
      lzc #(.WIDTH(NumIn), .MODE(1'b0)) i_lzc_lower(.in_i(lower_mask), .cnt_o(lower_idx), .empty_o());
      assign next_idx = upper_empty ? lower_idx : upper_idx; assign rr_d = (gnt_i && req_o) ? next_idx : rr_q;
    end else begin : gen_unfair_arb assign rr_d = (gnt_i && req_o) ? ((rr_q == idx_t'(NumIn-1)) ? '0 : rr_q + 1'b1) : rr_q; end
    always_ff @(posedge clk_i or negedge rst_ni) begin : p_rr_regs if (!rst_ni) rr_q <= '0; else if (flush_i) rr_q <= '0; else rr_q <= rr_d; end
  end
  assign gnt_nodes[0] = gnt_i;
  for (genvar level = 0; unsigned'(level) < NumLevels; level++) begin : gen_levels
    for (genvar l = 0; l < 2**level; l++) begin : gen_level
      logic sel; localparam int unsigned Idx0 = 2**level-1+l; localparam int unsigned Idx1 = 2**(level+1)-1+l*2;
      if (unsigned'(level) == NumLevels-1) begin : gen_first_level
        if (unsigned'(l) * 2 < NumIn-1) begin : gen_reduce
          assign req_nodes[Idx0] = req_d[l*2] | req_d[l*2+1];
          assign sel = ~req_d[l*2] | req_d[l*2+1] & rr_q[NumLevels-1-level];
          assign index_nodes[Idx0] = idx_t'(sel); assign data_nodes[Idx0] = (sel) ? data_i[l*2+1] : data_i[l*2];
          assign gnt_o[l*2] = gnt_nodes[Idx0] & (AxiVldRdy | req_d[l*2]) & ~sel; assign gnt_o[l*2+1] = gnt_nodes[Idx0] & (AxiVldRdy | req_d[l*2+1]) & sel;
        end
        if (unsigned'(l) * 2 == NumIn-1) begin : gen_first
          assign req_nodes[Idx0] = req_d[l*2]; assign index_nodes[Idx0] = '0; assign data_nodes[Idx0] = data_i[l*2]; assign gnt_o[l*2] = gnt_nodes[Idx0] & (AxiVldRdy | req_d[l*2]);
        end
        if (unsigned'(l) * 2 > NumIn-1) begin : gen_out_of_range
          assign req_nodes[Idx0] = 1'b0; assign index_nodes[Idx0] = idx_t'('0); assign data_nodes[Idx0] = DataType'('0);
        end
      end else begin : gen_other_levels
        assign req_nodes[Idx0] = req_nodes[Idx1] | req_nodes[Idx1+1];
        assign sel = ~req_nodes[Idx1] | req_nodes[Idx1+1] & rr_q[NumLevels-1-level];
        assign index_nodes[Idx0] = (sel) ? idx_t'({1'b1, index_nodes[Idx1+1][NumLevels-unsigned'(level)-2:0]}) : idx_t'({1'b0, index_nodes[Idx1][NumLevels-unsigned'(level)-2:0]});
        assign data_nodes[Idx0] = (sel) ? data_nodes[Idx1+1] : data_nodes[Idx1];
        assign gnt_nodes[Idx1] = gnt_nodes[Idx0] & ~sel; assign gnt_nodes[Idx1+1] = gnt_nodes[Idx0] & sel;
      end
    end
  end
endmodule
module lzc #(parameter int unsigned WIDTH = 2, parameter bit MODE = 1'b0, parameter int unsigned CW = WIDTH > 1 ? $clog2(WIDTH) : 1)(
  input logic [WIDTH-1:0] in_i, output logic [CW-1:0] cnt_o, output logic empty_o);
  if (WIDTH == 1) begin : g1
    assign cnt_o[0] = !in_i[0]; assign empty_o = !in_i[0];
  end else begin : g_lzc
    localparam int unsigned NL = $clog2(WIDTH);
    logic [WIDTH-1:0][NL-1:0] index_lut;
    logic [2**NL-1:0] sel_nodes;
    logic [2**NL-1:0][NL-1:0] index_nodes;
    logic [WIDTH-1:0] in_tmp;
    always_comb begin : flip
      for (int unsigned i = 0; i < WIDTH; i++) in_tmp[i] = MODE ? in_i[WIDTH-1-i] : in_i[i];
    end
    for (genvar j = 0; unsigned'(j) < WIDTH; j++) begin : g_l assign index_lut[j] = (NL)'(unsigned'(j)); end
    for (genvar level = 0; unsigned'(level) < NL; level++) begin : g_levels
      if (unsigned'(level) == NL - 1) begin : g_last
        for (genvar k = 0; k < 2**level; k++) begin : gl
          if (unsigned'(k) * 2 < WIDTH - 1) begin : a
            assign sel_nodes[2**level-1+k] = in_tmp[k*2] | in_tmp[k*2+1];
            assign index_nodes[2**level-1+k] = (in_tmp[k*2] == 1'b1) ? index_lut[k*2] : index_lut[k*2+1];
          end
          if (unsigned'(k) * 2 == WIDTH - 1) begin : b
            assign sel_nodes[2**level-1+k] = in_tmp[k*2];
            assign index_nodes[2**level-1+k] = index_lut[k*2];
          end
          if (unsigned'(k) * 2 > WIDTH - 1) begin : c
            assign sel_nodes[2**level-1+k] = 1'b0;
            assign index_nodes[2**level-1+k] = '0;
          end
        end
      end else begin : g_n
        for (genvar l = 0; l < 2**level; l++) begin : gl
          assign sel_nodes[2**level-1+l] = sel_nodes[2**(level+1)-1+l*2] | sel_nodes[2**(level+1)-1+l*2+1];
          assign index_nodes[2**level-1+l] = (sel_nodes[2**(level+1)-1+l*2] == 1'b1) ? index_nodes[2**(level+1)-1+l*2] : index_nodes[2**(level+1)-1+l*2+1];
        end
      end
    end
    assign cnt_o = NL > 0 ? index_nodes[0] : '0;
    assign empty_o = NL > 0 ? ~sel_nodes[0] : ~(|in_i);
  end
endmodule
module spill_register #(parameter type T = logic)(input logic clk_i, rst_ni, valid_i, output logic ready_o, input T data_i, output logic valid_o, input logic ready_i, output T data_o);
  T a_data_q; logic a_full_q; logic a_fill, a_drain; T b_data_q; logic b_full_q; logic b_fill, b_drain;
  always_ff @(posedge clk_i or negedge rst_ni) begin : ps_a_data if (!rst_ni) a_data_q <= T'('0); else if (a_fill) a_data_q <= data_i; end
  always_ff @(posedge clk_i or negedge rst_ni) begin : ps_a_full if (!rst_ni) a_full_q <= 0; else if (a_fill || a_drain) a_full_q <= a_fill; end
  always_ff @(posedge clk_i or negedge rst_ni) begin : ps_b_data if (!rst_ni) b_data_q <= T'('0); else if (b_fill) b_data_q <= a_data_q; end
  always_ff @(posedge clk_i or negedge rst_ni) begin : ps_b_full if (!rst_ni) b_full_q <= 0; else if (b_fill || b_drain) b_full_q <= b_fill; end
  assign a_fill = valid_i && ready_o; assign a_drain = (a_full_q && !b_full_q); assign b_fill = a_drain && (!ready_i); assign b_drain = (b_full_q && ready_i);
  assign ready_o = !a_full_q || !b_full_q; assign valid_o = a_full_q | b_full_q; assign data_o = b_full_q ? b_data_q : a_data_q;
endmodule
module b2 #(parameter int N = 5)(input logic clk_i, rst_ni, flush_i, input logic [N-1:0] v_i, output logic [N-1:0] r_o, input logic [N-1:0][15:0] d_i, output logic v_o, input logic r_i, output logic [15:0] d_o, output logic [2:0] src_o, output logic [N-1:0][1:0] use_o);
  typedef struct packed { logic [2:0] src; logic last; logic [11:0] data; } flit_t;
  flit_t [N-1:0] f; logic [N-1:0] fv, fr, full, empty; flit_t am; logic av, ar; logic [2:0] ai;
  for (genvar i = 0; i < N; i++) begin : g
    flit_t t; assign t = '{src: 3'(i), last: d_i[i][15], data: d_i[i][11:0]};
    fifo_v3 #(.FALL_THROUGH(i[0]), .DEPTH(3), .dtype(flit_t)) i_f(.clk_i, .rst_ni, .flush_i, .testmode_i(1'b0), .full_o(full[i]), .empty_o(empty[i]), .usage_o(use_o[i]), .data_i(t), .push_i(v_i[i] & ~full[i]), .data_o(f[i]), .pop_i(fv[i] & fr[i]));
    assign fv[i] = ~empty[i]; assign r_o[i] = ~full[i];
  end
  rr_arb_tree #(.NumIn(N), .DataType(flit_t), .LockIn(1'b1), .AxiVldRdy(1'b1)) i_arb(.clk_i, .rst_ni, .flush_i, .rr_i('0), .req_i(fv), .gnt_o(fr), .data_i(f), .req_o(av), .gnt_i(ar), .data_o(am), .idx_o(ai));
  spill_register #(.T(flit_t)) i_s(.clk_i, .rst_ni, .valid_i(av), .ready_o(ar), .data_i(am), .valid_o(v_o), .ready_i(r_i), .data_o(d_o));
  assign src_o = ai;
endmodule
