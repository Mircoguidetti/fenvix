module v01 (input logic clk, rst_n, input logic req, ack, output logic [2:0] st, output logic busy);
  typedef enum logic [2:0] {IDLE = 3'd0, RUN = 3'd1, WAIT_ = 3'd2, DONE = 3'd3, XXX = 'x} state_e; state_e state, next;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) state <= IDLE; else state <= next;
  always_comb begin next = XXX; busy = 1'b1; case (state) IDLE: begin busy = 1'b0; next = req ? RUN : IDLE; end RUN: next = WAIT_; WAIT_: next = ack ? DONE : WAIT_; DONE: next = IDLE; default: next = XXX; endcase end
  assign st = state;
endmodule
