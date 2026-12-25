// The only modules of the CL in which a signal goes from one clock to another: fnxk_cross (a register, or a Gray pointer), fnxk_level_in (a
// signal with no clock) and fnxk_fifo (a queue). bench/crossings.py checks on the netlist that no other wire does it, and that the register on
// the sending side feeds the first receiving one with no logic between them; the Vivado constraints (aws/) look for these register names:
//   from_reg   sending side            meta_reg   first register of the receiving side            mem_reg, out_reg   memory and output of the queue
//
// With -DFNXK_JITTER (simulation only) every bit that crosses arrives, at random, one receiving cycle late, each bit by itself, and a row read
// from a queue less than two receiving cycles after it was written comes out wrong. Without it nothing here is random.

module fnxk_cross #(
  parameter int W = 1,                         // more than one bit only for a Gray code
  parameter int N = 3,                         // registers on the receiving side
  parameter logic INIT = 1'b0                  // all of them when the FPGA is loaded, before any clock
) (
  input  logic         clk_a, input logic [W-1:0] next_a,        // what the sending register takes at the next edge
  output logic [W-1:0] now_a,                                    // the sending register
  input  logic         clk_b, output logic [W-1:0] q_b
);
  logic [W-1:0] from = {W{INIT}};
  always_ff @(posedge clk_a) from <= next_a;
  assign now_a = from;
  fnxk_level_in #(.W(W), .N(N), .INIT(INIT)) u_in (.clk(clk_b), .d(from), .q(q_b));
endmodule

module fnxk_level_in #(
  parameter int W = 1,
  parameter int N = 3,
  parameter logic INIT = 1'b0
) (
  input  logic         clk,
  input  logic [W-1:0] d,
  output logic [W-1:0] q
);
  (* ASYNC_REG = "TRUE" *) logic [W-1:0] meta = {W{INIT}};
  (* ASYNC_REG = "TRUE" *) logic [N-1:1][W-1:0] settled = {(N-1)*W{INIT}};
`ifdef FNXK_JITTER
  logic [W-1:0] earlier = {W{INIT}};
  always_ff @(posedge clk) begin
    earlier <= d;
    for (int b = 0; b < W; b++) meta[b] <= $urandom_range(1) == 1 ? earlier[b] : d[b];
  end
`else
  always_ff @(posedge clk) meta <= d;
`endif
  always_ff @(posedge clk) begin
    settled[1] <= meta;
    for (int i = 2; i < N; i++) settled[i] <= settled[i-1];
  end
  assign q = settled[N-1];
endmodule

// Queue between two clocks: 2^A rows in LUTs, Gray pointers, output from a register. Order kept, one row per cycle on each side.
// `clr`: puts the pointers of that side to zero. Both sides must be cleared before either works again, and while one side is being cleared the
// other must not look at it: who uses the queue sees to it by closing `r_open` and stopping the writes first (fnxk_control.sv, fnxk_flush.sv).
module fnxk_fifo #(
  parameter int W = 8,
  parameter int A = 5
) (
  input  logic         w_clk, w_clr,
  input  logic         w_valid, output logic w_ready, input logic [W-1:0] w_data,
  input  logic         r_clk, r_clr,
  input  logic         r_open,                 // 0: no new row goes to the output; the one already there stays
  output logic         r_valid, input logic r_ready, output logic [W-1:0] r_data
);
  function automatic logic [A:0] gray(input logic [A:0] b);
    return b ^ (b >> 1);
  endfunction
  (* ram_style = "distributed" *) logic [W-1:0] mem [2**A];
  logic [A:0] w_bin, w_bin_n, w_gray, w_gray_r;                  // _r, _w: the pointer of the other side as seen from here
  logic [A:0] r_bin, r_bin_n, r_gray, r_gray_w;

  // writing side
  wire write = w_valid && w_ready;
  assign w_ready = w_gray != {~r_gray_w[A:A-1], r_gray_w[A-2:0]};
  assign w_bin_n = w_clr ? '0 : w_bin + (A+1)'(write);
  always_ff @(posedge w_clk) begin
    w_bin <= w_bin_n;
    if (write) mem[w_bin[A-1:0]] <= w_data;
  end
  fnxk_cross #(.W(A+1)) u_w (.clk_a(w_clk), .next_a(gray(w_bin_n)), .now_a(w_gray), .clk_b(r_clk), .q_b(w_gray_r));

  // reading side
  logic         out_v;
  logic [W-1:0] out;
  wire          read = r_open && r_gray != w_gray_r && (!out_v || r_ready);
  assign r_bin_n = r_clr ? '0 : r_bin + (A+1)'(read);
  assign r_valid = out_v;
  assign r_data = out;
  always_ff @(posedge r_clk) begin
    r_bin <= r_bin_n;
    out_v <= !r_clr && (read || (out_v && !r_ready));
  end
  fnxk_cross #(.W(A+1)) u_r (.clk_a(r_clk), .next_a(gray(r_bin_n)), .now_a(r_gray), .clk_b(w_clk), .q_b(r_gray_w));
`ifdef FNXK_JITTER
  longint written [2**A], edge_before, cycle_before;             // the shorter of the last two cycles counts: the clock may have been stopped
  always_ff @(posedge w_clk) if (write) written[w_bin[A-1:0]] <= $time;
  always_ff @(posedge r_clk) begin
    edge_before <= $time;
    cycle_before <= $time - edge_before;
    if (read) out <= $time - written[r_bin[A-1:0]] < 2 * ($time - edge_before < cycle_before ? $time - edge_before : cycle_before)
                     ? ~mem[r_bin[A-1:0]] : mem[r_bin[A-1:0]];
  end
`else
  always_ff @(posedge r_clk) if (read) out <= mem[r_bin[A-1:0]];
`endif
endmodule
