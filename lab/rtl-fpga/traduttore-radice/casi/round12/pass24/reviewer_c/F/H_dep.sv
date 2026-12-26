module top(input clk, input push, input [15:0] d, output logic [15:0] q, output logic full, output [15:0] y, e);
  parameter int DEPTH = 16;
  logic [15:0] k;
  function automatic logic [3:0] take(output logic [15:0] v); v = d; return d[3:0]; endfunction
  always_comb begin k = 16'd0; full = 1'b1; if (take(k) < 8'(DEPTH)) full = 1'b0; end
  assign y = k; assign e = d; assign q = 0;
endmodule
