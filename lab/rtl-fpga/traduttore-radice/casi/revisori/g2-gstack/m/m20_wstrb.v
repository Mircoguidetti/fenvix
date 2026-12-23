module q(input clk, input rst, input we, input [31:0] nd, input [3:0] st, output [31:0] o);
  reg [31:0] r = 0; assign o = r;
  function [31:0] apply_wstrb; input [31:0] prior_data, new_data; input [3:0] wstrb; integer k;
    for (k = 0; k < 4; k = k + 1) apply_wstrb[k*8 +: 8] = wstrb[k] ? new_data[k*8 +: 8] : prior_data[k*8 +: 8];
  endfunction
  always @(posedge clk) if (rst) r <= 0; else if (we) r <= apply_wstrb(r, nd, st);
endmodule
