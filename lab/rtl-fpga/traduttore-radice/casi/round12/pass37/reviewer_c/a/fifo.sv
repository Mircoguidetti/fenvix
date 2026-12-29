module fifo #(parameter type T = logic [7:0], parameter int DEPTH = 5) (input logic clk, rst_n, flush, input logic push, output logic full, input T din, input logic pop, output logic empty, output T dout, output logic [$clog2(DEPTH+1)-1:0] cnt);
  localparam int PW = $clog2(DEPTH);
  T mem [DEPTH]; logic [PW-1:0] wp, rp;
  function automatic logic [PW-1:0] inc(logic [PW-1:0] p); return p == PW'(DEPTH-1) ? '0 : p + 1'b1; endfunction
  wire do_push = push & ~full, do_pop = pop & ~empty;
  assign full = cnt == DEPTH; assign empty = cnt == 0; assign dout = mem[rp];
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) {wp, rp, cnt} <= '0;
    else if (flush) {wp, rp, cnt} <= '0;
    else begin
      if (do_push) wp <= inc(wp);
      if (do_pop) rp <= inc(rp);
      case ({do_push, do_pop}) 2'b10: cnt <= cnt + 1; 2'b01: cnt <= cnt - 1; default: cnt <= cnt; endcase
    end
  always_ff @(posedge clk) if (do_push) mem[wp] <= din;
endmodule
module fifo_top (input logic clk, rst_n, flush, push, pop, input logic [3:0] tag, input logic [15:0] d, output logic full, empty, output logic [3:0] ot, output logic [15:0] od, output logic [2:0] cnt);
  typedef struct packed {logic [3:0] tag; logic [1:0][7:0] d;} pkt_t; pkt_t i, o;
  assign i = '{tag: tag, d: d}; assign ot = o.tag; assign od = o.d;
  fifo #(.T(pkt_t), .DEPTH(5)) u(.*, .din(i), .dout(o));
endmodule
