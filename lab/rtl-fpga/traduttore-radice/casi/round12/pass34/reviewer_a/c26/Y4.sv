module t(input clk, input we, input [1:0] wa, ra, input [7:0] d, input wen, output [7:0] w, output v);
  typedef struct packed {logic par; logic [7:0] d;} e_t; e_t m [0:3]; reg we_q; reg [1:0] wa_q; reg [7:0] d_q;
  always_ff @(posedge clk) begin we_q <= we; wa_q <= wa; d_q <= d; end
  always_latch if (!clk && we_q) m[wa_q].d = d_q; assign w = m[ra].d; assign v = ^m[ra];
endmodule
