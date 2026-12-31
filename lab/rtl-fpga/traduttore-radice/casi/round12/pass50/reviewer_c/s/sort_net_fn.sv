typedef logic [3:0][3:0] s4_t;
module sort_net_fn (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic s4_t srt(input s4_t x); logic [3:0] t; srt = x; for (int i = 0; i < 3; i++) for (int j = 0; j < 3 - i; j++) if (srt[j] > srt[j+1]) begin t = srt[j]; srt[j] = srt[j+1]; srt[j+1] = t; end endfunction assign y = srt(d);
endmodule
