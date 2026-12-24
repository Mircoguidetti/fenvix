// exchange_skid: nothing lost, doubled, changed or out of order; stable while it waits; at most two beats inside; never idle or closed
// without a reason. Environment: nothing assumed, except one cycle of reset at the start. Reset may come back at any time.
module skid_props #(parameter int W = 577) (input logic clk, rst, s_valid, m_ready, pick, input logic [W-1:0] s_data);
  logic s_ready, m_valid;
  logic [W-1:0] m_data;
  exchange_skid #(.W(W)) dut (.clk, .rst, .s_valid, .s_ready, .s_data, .m_valid, .m_ready, .m_data);

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

  wire in = s_valid && s_ready, out = m_valid && m_ready;
  logic [1:0] inside;                          // beats taken and not yet given back
  logic       watch, held, stuck, was_rst;     // one beat, any one, followed from the entrance to the exit
  logic [1:0] ahead;                           // beats that must leave before it
  logic [W-1:0] seen, was;
  always_ff @(posedge clk) begin
    held <= m_valid && !m_ready; was <= m_data; stuck <= !m_ready; was_rst <= rst;
    if (rst) begin inside <= '0; watch <= 1'b0; end
    else begin
      inside <= inside + 2'(in) - 2'(out);
      if (!watch) begin
        if (in && pick) begin watch <= 1'b1; seen <= s_data; ahead <= inside - 2'(out); end
      end else if (out) begin
        if (ahead == 0) watch <= 1'b0; else ahead <= ahead - 2'd1;
      end
    end
  end
  always_comb if (started && !was_rst) begin
    if (held) a_stable: assert (m_valid && m_data == was);
    if (watch && m_valid && ahead == 0) a_data: assert (m_data == seen);
    if (watch) a_order: assert (ahead < inside);
    a_two: assert (inside <= 2'd2);
    a_no_hole: assert (m_valid == (inside != 0));               // a beat inside is offered at once, and nothing else is
    a_open: assert (s_ready == (inside != 2'd2));               // closed only when both places are taken
    if (!s_ready) a_blame: assert (stuck);                      // and only because the output did not move
  end
  always_comb if (started && was_rst) a_reset: assert (s_ready && !m_valid);
  always_comb if (started) begin
    c_full: cover (inside == 2'd2 && !rst);
    c_second: cover (watch && ahead == 2'd1 && inside == 2'd2);
    c_both: cover (in && out && inside == 2'd1);
    c_after_full: cover (inside == 2'd1 && stuck == 1'b0 && watch && ahead == 0 && in);
  end
endmodule
