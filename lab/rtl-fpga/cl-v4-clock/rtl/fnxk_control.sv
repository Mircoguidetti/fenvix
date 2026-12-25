// Starts and stops the core side. Everything is decided here, on the 250 MHz side, which always has its clock:
//   LOCK     the clock generator is not ready yet: core side in reset, the 250 side answers the host by itself (`dead`). Once out of lock, the
//            generator comes back only after a reset of its own (UG974), and the shell may reset just when the clock is lost, or before its input clock
//            is back: so it is reset again every 65,536 cycles (262 us; it needs at most 100 us, DS923) until it is ready
//   RESET    clock there: waits until the core side says it has been in reset long enough, then clears its own ends of the queues. Not in the first
//            32 cycles: if the shell resets during LEAVE, the core side may be leaving its reset, and what it said before is still on its way
//   LEAVE    takes the reset away and waits until the core side says it has left it
//   UP       queues open
//   LOST     the clock has gone away with the queues open, so something may be missing: like LOCK, but stays so until the next reset of the shell
// Until the queues open there is nothing to lose: if the clock goes away in RESET, CLEAR or LEAVE, the generator is reset and everything begins again
// from LOCK. The shell may reset just while the clock is going away: then LOCK still sees the old `locked`, and leaves for a moment.
// The core side learns that it must reset only from here, after the 250 side has closed the queues: so no pointer moves under the eyes of a
// side that is still reading. The core side has no asynchronous reset; it is born in reset (INIT), before its clock is there.
module fnxk_control #(
  parameter int RETRY = 16                     // LOCK: the generator is reset again after 2^RETRY cycles, more than it needs to lock; at least 10
) (
  input  logic clk_f, rst_f,                   // 250 MHz, and the reset of the shell
  input  logic clk_c,                          // cores
  input  logic locked,                         // from the generator: no clock of its own
  output logic mmcm_rst,
  output logic open, dead, lost,               // clk_f. Neither open nor dead: about to open, requests wait
  output logic clr_f,                          // clk_f: clear the 250 side of every queue
  output logic rst_c                           // clk_c: reset of the core side
);
  typedef enum logic [2:0] {LOCK, RESET, CLEAR, LEAVE, UP, LOST} state_t;
  state_t     st = LOCK;
  logic       locked_f, in_reset_f, hold_c;
  logic [RETRY-1:0] cnt = '0;                  // how long in this state; LOCK after a reset of the shell: it only goes round. RESET and LEAVE: after 1,023 there is no clock, whatever `locked` says
  logic [3:0] restart = '0;                    // generator: 15..8 in reset, 7..1 `locked` has time to fall. Not touched by rst_f: a pulse may not be cut
  wire        starting = st == RESET || st == CLEAR || st == LEAVE;
  wire        slow = &cnt[9:0] && ((st == RESET && !in_reset_f) || (st == LEAVE && in_reset_f));
  fnxk_level_in u_locked (.clk(clk_f), .d(locked), .q(locked_f));

  always_ff @(posedge clk_f) begin
    cnt <= cnt + 1'b1;
    if (st == LOST || (st == LOCK && &cnt && !locked_f)) restart <= '1;
    else if (restart != 0) restart <= restart - 1'b1;
    if (rst_f) begin
      st <= LOCK;
    end else case (st)
      LOCK: if (restart == 0 && locked_f) begin st <= RESET; cnt <= '0; end
      RESET: if (in_reset_f && cnt[9:5] != 0) begin st <= CLEAR; cnt <= '0; end
      CLEAR: if (cnt[3]) begin st <= LEAVE; cnt <= '0; end
      LEAVE: if (!in_reset_f) st <= UP;
      UP: if (!locked_f) st <= LOST;
      LOST: ;
      default: st <= LOCK;
    endcase
    if (!rst_f && starting && (!locked_f || slow)) begin st <= LOCK; cnt <= '0; restart <= '1; end
  end
  assign mmcm_rst = restart[3];
  assign open = st == UP;
  assign dead = st == LOCK || st == LOST;
  assign lost = st == LOST;
  assign clr_f = st == CLEAR;

  /* verilator lint_off PINCONNECTEMPTY */
  fnxk_cross #(.INIT(1'b1)) u_hold (.clk_a(clk_f), .next_a(rst_f || !(st == LEAVE || st == UP)), .now_a(), .clk_b(clk_c), .q_b(hold_c));
  logic [5:0] held = '0;                       // cycles spent in reset: the registers of the cores that have none must empty (35 cycles at 8 x 8)
  logic       in_reset = 1'b1;
  assign rst_c = in_reset;
  always_ff @(posedge clk_c) begin
    in_reset <= hold_c;
    held <= !in_reset ? '0 : held + 6'(!(&held));
  end
  fnxk_cross u_in_reset (.clk_a(clk_c), .next_a(in_reset && hold_c && &held), .now_a(), .clk_b(clk_f), .q_b(in_reset_f));
  /* verilator lint_on PINCONNECTEMPTY */
endmodule
