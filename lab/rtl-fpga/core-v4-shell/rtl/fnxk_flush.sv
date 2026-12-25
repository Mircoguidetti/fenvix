// Empties the four queues between machine and exchange when the host resets the cores (register 0x30): rows of the old session may still be
// in them. Order: the core side closes and asks; the 250 side closes, clears its ends and answers; the core side clears its ends and stops
// asking; the 250 side opens and takes the answer back; only then the core side opens.
module fnxk_flush (
  input  logic clk_c, rst_c,
  input  logic rst_core,                       // register 0x30, bit 0
  output logic closed_c, clr_c,                // clk_c: the machine can neither send nor receive; clear the core side of the four queues
  input  logic clk_f,
  output logic closed_f                        // clk_f: closed, and clear the 250 side
);
  typedef enum logic [1:0] {OPEN, ASK, CLEAR, WAIT} state_t;
  state_t     st;
  logic       seen, done_c, ask;
  logic [2:0] cnt;
  wire        starts = rst_core && !seen;
  assign closed_c = starts || st != OPEN;
  assign clr_c = rst_c || st == CLEAR;
  always_ff @(posedge clk_c) begin
    cnt <= st == CLEAR ? cnt + 1'b1 : '0;
    if (rst_c) begin
      st <= OPEN; seen <= 1'b0;
    end else begin
      if (!rst_core) seen <= 1'b0;
      case (st)
        OPEN: if (starts) begin st <= ASK; seen <= 1'b1; end
        ASK: if (done_c) st <= CLEAR;
        CLEAR: if (&cnt) st <= WAIT;
        WAIT: if (!done_c) st <= OPEN;
      endcase
    end
  end
  assign ask = !rst_c && (st == ASK || st == CLEAR);
  /* verilator lint_off PINCONNECTEMPTY */
  fnxk_cross u_ask (.clk_a(clk_c), .next_a(ask), .now_a(), .clk_b(clk_f), .q_b(closed_f));
  fnxk_cross u_done (.clk_a(clk_f), .next_a(closed_f), .now_a(), .clk_b(clk_c), .q_b(done_c));
  /* verilator lint_on PINCONNECTEMPTY */
endmodule
