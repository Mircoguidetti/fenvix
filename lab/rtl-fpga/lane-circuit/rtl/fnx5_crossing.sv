// The two crossings between the lane and the normal cores (CORSIA-v4.md §5, docs/rtl-fpga/lane-circuit/PIANO.md §3.2). No register goes straight to every
// core and none depends on all of them: the cores are spread over the whole chip. Who wrote the program guarantees at most one message per port and per
// core in each cycle; two of them light an error, and one is lost.
//
// No reset, like the registers between the cores: it would be a wire to the whole chip. After a reset the messages on their way are gone in SC cycles, fewer than
// the writes that the host needs before it can start again.
//
// SC cycles from the register where the message leaves to the cycle in which it is written. Four are needed; more ones are wire.

// cores -> lane. c_v is in a register of the core at cycle t+L; the port writes at the end of t+L+SC.
module fnx5_to_lane #(parameter int N = 9, parameter int SC = 4) (
  input  logic         clk,
  input  logic [N-1:0] c_v,
  input  logic [2:0]   c_port [N],
  input  logic [7:0]   c_rd [N],
  input  logic [15:0]  c_val [N],
  output logic [7:0]   a_v,
  output logic [7:0]   a_rd [8],
  output logic [15:0]  a_val [8],
  output logic         e_two
);
  localparam int G = 4, NG = (N + G - 1) / G;               // groups of 4 cores: a choice of 4 is one LUT for each bit
  localparam int C = 6, NC = (NG + C - 1) / C;              // clusters of 6 groups
  logic [NG-1:0] e_g;
  logic [NC-1:0] e_c;
  logic [7:0]    g_v [NG], cl_v [NC];                       // [group][port]
  logic [23:0]   g_d [NG][8], cl_d [NC][8];
  generate
    for (genvar g = 0; g < NG; g++) begin : g_group
      logic [23:0] d [G];                                   // 1: the messages wait here while the group chooses
      logic [7:0]  p_v;
      logic [1:0]  p_i [8];
      wire  [G-1:0] on;
      wire  [2:0]   port [G];
      for (genvar i = 0; i < G; i++) begin : g_in
        if (g * G + i < N) begin : g_on
          assign on[i] = c_v[g*G+i]; assign port[i] = c_port[g*G+i];
          always_ff @(posedge clk) d[i] <= {c_rd[g*G+i], c_val[g*G+i]};
        end else begin : g_on
          assign on[i] = 1'b0; assign port[i] = 3'd0; assign d[i] = '0;
        end
      end
      always_ff @(posedge clk) begin : choose_group
        logic two;
        two = 1'b0;
        for (int p = 0; p < 8; p++) begin : choose
          logic [G-1:0] m;
          for (int i = 0; i < G; i++) m[i] = on[i] && port[i] == 3'(p);
          p_v[p] <= |m;
          p_i[p] <= {m[3] | m[2], m[3] | m[1]};
          two |= (m & (m - 1'b1)) != 0;
          g_v[g][p] <= p_v[p];                      // 2: one message of the group for each port, 0 when there is none
          if (!p_v[p]) g_d[g][p] <= '0; else g_d[g][p] <= d[p_i[p]];
        end
        e_g[g] <= two;
      end
    end
    for (genvar c = 0; c < NC; c++) begin : g_cluster       // 3: the OR of a cluster
      always_ff @(posedge clk) begin : join_cluster
        logic two;
        two = 1'b0;
        for (int p = 0; p < 8; p++) begin : join_groups
          logic        any;
          logic [23:0] d;
          any = 1'b0; d = '0;
          for (int g = c * C; g < NG && g < (c + 1) * C; g++) begin two |= any && g_v[g][p]; any |= g_v[g][p]; d |= g_d[g][p]; end
          cl_v[c][p] <= any; cl_d[c][p] <= d;
        end
        e_c[c] <= two;
      end
    end
  endgenerate
  // 4: the OR of the clusters, then the registers in more. They are there to shorten the wires: in a shift register of LUTs they would all be in one place
  (* shreg_extract = "no" *) logic [7:0]  w_v [4:SC];
  (* shreg_extract = "no" *) logic [23:0] w_d [4:SC][8];
  logic        e_4;
  always_ff @(posedge clk) begin : join_clusters
    logic two;
    two = 1'b0;
    for (int p = 0; p < 8; p++) begin : ports
      logic        any;
      logic [23:0] d;
      any = 1'b0; d = '0;
      for (int c = 0; c < NC; c++) begin two |= any && cl_v[c][p]; any |= cl_v[c][p]; d |= cl_d[c][p]; end
      w_v[4][p] <= any; w_d[4][p] <= d;
    end
    e_4 <= two;
    for (int k = 5; k <= SC; k++) begin w_v[k] <= w_v[k-1]; w_d[k] <= w_d[k-1]; end
    e_two <= (|e_g) || (|e_c) || e_4;
  end
  always_comb begin
    a_v = w_v[SC];
    for (int p = 0; p < 8; p++) {a_rd[p], a_val[p]} = w_d[SC][p];
  end
  if (SC < 4) begin : g_sizes
    $fatal(1, "fnx5_to_lane: SC at least 4");
  end
endmodule

// lane -> cores. s_v is the first of the SC registers, at cycle t+LF+1; the core writes at the end of t+LF+SC.
module fnx5_from_lane #(parameter int NX = 3, parameter int NY = 3, parameter int SC = 4) (
  input  logic        clk,
  input  logic [7:0]  s_v,
  input  logic [7:0]  s_x [8], s_y [8], s_rd [8],
  input  logic [15:0] s_val [8],
  output logic [NX*NY-1:0] o_v,
  output logic [7:0]  o_rd [NX*NY],
  output logic [15:0] o_val [NX*NY],
  output logic [NX*NY-1:0] e_two
);
  typedef struct packed { logic v; logic [7:0] x, y; logic [23:0] d; } message_t;
  message_t w [8];                                          // what goes to the rows
  if (SC > 4) begin : g_more                                // the registers in more, before the rows
    (* shreg_extract = "no" *) message_t q [5:SC][8];
    always_ff @(posedge clk) begin
      for (int s = 0; s < 8; s++) q[5][s] <= '{v: s_v[s], x: s_x[s], y: s_y[s], d: {s_rd[s], s_val[s]}};
      for (int k = 6; k <= SC; k++) for (int s = 0; s < 8; s++) q[k][s] <= q[k-1][s];
    end
    always_comb for (int s = 0; s < 8; s++) w[s] = q[SC][s];
  end else begin : g_none
    always_comb for (int s = 0; s < 8; s++) w[s] = '{v: s_v[s], x: s_x[s], y: s_y[s], d: {s_rd[s], s_val[s]}};
  end
  generate
    for (genvar y = 0; y < NY; y++) begin : g_row
      (* keep = "true" *) logic [7:0] r_v;                  // 2: a copy for each row
      (* keep = "true" *) logic [7:0] r_x [8];
      (* keep = "true" *) logic [23:0] r_d [8], r_e [8];
      always_ff @(posedge clk)
        for (int s = 0; s < 8; s++) begin
          r_v[s] <= w[s].v && w[s].y == 8'(y); r_x[s] <= w[s].x; r_d[s] <= w[s].d; r_e[s] <= r_d[s];
        end
      for (genvar x = 0; x < NX; x++) begin : g_core
        logic       c_v;                                    // 3: is there one for this core, and of which slot
        logic [2:0] c_i;
        logic [7:0] m;
        always_comb for (int s = 0; s < 8; s++) m[s] = r_v[s] && r_x[s] == 8'(x);
        always_ff @(posedge clk) begin
          c_v <= |m;
          c_i <= {m[7] | m[6] | m[5] | m[4], m[7] | m[6] | m[3] | m[2], m[7] | m[5] | m[3] | m[1]};
          e_two[y*NX+x] <= (m & (m - 1'b1)) != 0;
          o_v[y*NX+x] <= c_v;                       // 4: its message, 0 when there is none
          if (!c_v) {o_rd[y*NX+x], o_val[y*NX+x]} <= '0; else {o_rd[y*NX+x], o_val[y*NX+x]} <= r_e[c_i];
        end
      end
    end
  endgenerate
  if (SC < 4 || NX > 255 || NY > 255) begin : g_sizes
    $fatal(1, "fnx5_from_lane: SC at least 4, NX and NY at most 255");
  end
endmodule
