// popcount of 4096 bits by a loop, priority of 1024 with break, transpose of 64 x 64 bytes on a 32768 bit bus, cam of 512 words
module t21 (input logic clk, input logic [4095:0] x, input logic [1023:0] p, output logic [12:0] n, output logic [9:0] f, output logic fv); logic [12:0] c; logic [9:0] g; logic gv;
  always_comb begin c = '0; for (int i = 0; i < 4096; i++) c += 13'(x[i]); end always_comb begin g = '0; gv = 0; for (int i = 0; i < 1024; i++) if (p[i]) begin g = 10'(i); gv = 1; break; end end
  always_ff @(posedge clk) begin n <= c; f <= g; fv <= gv; end
endmodule
