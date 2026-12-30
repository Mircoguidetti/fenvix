// weight-stationary systolic array, skew in / deskew out
package tpu_pkg;
  parameter int unsigned DW = 8;
  parameter int unsigned AW = 24;
  typedef logic signed [DW-1:0] data_t;
  typedef logic signed [AW-1:0] acc_t;
  typedef struct packed { logic valid; logic last; data_t act; } act_t;
  typedef struct packed { logic valid; acc_t psum; } psum_t;
  function automatic acc_t mul_add(input data_t a, input data_t w, input acc_t p);
    return acc_t'(a * w) + p;
  endfunction
endpackage

module pe import tpu_pkg::*; (
  input  logic clk_i, rst_ni,
  input  logic load_i, swap_i,
  input  data_t w_i, output data_t w_o,
  input  act_t a_i, output act_t a_o,
  input  psum_t p_i, output psum_t p_o
);
  /*verilator no_inline_module*/ data_t w_shadow_q /*verilator public_flat_rw*/, w_q /*verilator public*/;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      w_shadow_q <= '0; w_q <= '0; a_o <= '0; p_o <= '0;
    end else begin
      if (load_i) w_shadow_q <= w_i;
      if (swap_i) w_q <= w_shadow_q;
      a_o.valid <= a_i.valid;
      if (a_i.valid) begin
        a_o.last <= a_i.last;
        a_o.act  <= a_i.act;
        p_o.psum <= mul_add(a_i.act, w_q, p_i.psum);
      end
      p_o.valid <= a_i.valid;
    end
  end
  assign w_o = w_shadow_q;
endmodule

module systolic import tpu_pkg::*; #(parameter int ROWS = 4, COLS = 4) (
  input  logic clk_i, rst_ni, load_i, swap_i,
  input  data_t [COLS-1:0] weight_i,
  input  act_t  [ROWS-1:0] act_i,
  output psum_t [COLS-1:0] psum_o,
  output logic  [ROWS-1:0] last_o
);
  data_t w [0:ROWS][0:COLS-1];
  act_t  a [0:ROWS-1][0:COLS];
  psum_t p [0:ROWS][0:COLS-1] /*verilator split_var*/;

  for (genvar r = 0; r < ROWS; r++) begin : g_skew
    if (r == 0) begin : g_none
      assign a[r][0] = act_i[r];
    end else begin : g_dly
      act_t sr [r];
      always_ff @(posedge clk_i or negedge rst_ni)
        if (!rst_ni) sr <= '{default: '0};
        else begin
          sr[0] <= act_i[r];
          for (int i = 1; i < r; i++) sr[i] <= sr[i-1];
        end
      assign a[r][0] = sr[r-1];
    end
    assign last_o[r] = a[r][COLS].last & a[r][COLS].valid;
  end
  for (genvar c = 0; c < COLS; c++) begin : g_col
    assign w[0][c] = weight_i[c];
    assign p[0][c] = '0;
    for (genvar r = 0; r < ROWS; r++) begin : g_row
      pe u_pe (.clk_i, .rst_ni, .load_i, .swap_i,
        .w_i(w[r][c]), .w_o(w[r+1][c]),
        .a_i(a[r][c]), .a_o(a[r][c+1]),
        .p_i(p[r][c]), .p_o(p[r+1][c]));
    end
    localparam int D = COLS - 1 - c;
    if (D == 0) begin : g_d0
      assign psum_o[c] = p[ROWS][c];
    end else begin : g_d
      psum_t [D-1:0] d_q;
      always_ff @(posedge clk_i or negedge rst_ni)
        if (!rst_ni) d_q <= '0;
        else d_q <= (D*$bits(psum_t))'({d_q, p[ROWS][c]});
      assign psum_o[c] = d_q[D-1];
    end
  end
endmodule
