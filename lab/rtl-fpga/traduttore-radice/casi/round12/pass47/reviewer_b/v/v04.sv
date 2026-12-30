// signed fir with symmetric rounding and saturation, param coefficient table built by a function
package v04_p; typedef logic signed [7:0] c_t; parameter int T=9; typedef c_t tab_t [T];
  function automatic tab_t mk(); for (int i=0;i<T;i++) mk[i] = c_t'((i*37 - 101) % 53 - (i[0] ? 7 : -9)); endfunction endpackage
module v04 import v04_p::*; (input logic clk, rst, en, input logic signed [11:0] x, output logic signed [9:0] y, output logic sat, output logic signed [31:0] e);
  localparam tab_t C = mk(); logic signed [11:0] z [T]; logic signed [22:0] acc; logic signed [22:0] rnd;
  always_comb begin acc = 0; foreach (z[i]) acc += z[i] * C[i]; rnd = (acc + (acc < 0 ? 23'sd63 : 23'sd64)) >>> 7; end
  always_ff @(posedge clk) if (rst) begin z <= '{default:0}; y <= 0; sat <= 0; e <= 0; end else if (en) begin z[0] <= x; for (int i=1;i<T;i++) z[i] <= z[i-1];
    if (rnd > 511) {sat, y} <= {1'b1, 10'sd511}; else if (rnd < -512) {sat, y} <= {1'b1, -10'sd512}; else {sat, y} <= {1'b0, rnd[9:0]}; e <= e + (acc / 23'sd128) - (acc % 128); end
endmodule
