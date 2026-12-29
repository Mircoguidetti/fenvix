// latch_high loop sampled clk =
module case_10407131(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge clk) begin y = $sampled(x); z = $sampled(fnx_m[0]); end
  reg s; reg [3:0] w; reg [3:0] c = 0; always @(posedge clk) c <= c + d; always_latch if (clk) begin s = c[0] ^ en; w = c; end
  wire a, b; assign b = s | a; assign a = sel & b; logic fnx_m [0:1]; always @(posedge clk) fnx_m[1] <= fnx_m[0] + 1; assign fnx_m[0] = b; wire [3:0] x = {w[3:1], a};
  assign o = y; assign p = {z, s, w, fnx_m[0]};
endmodule

// ['round11/run5/case_10407131.sv', 'case_10407131', '', '', '', 'two answers']
