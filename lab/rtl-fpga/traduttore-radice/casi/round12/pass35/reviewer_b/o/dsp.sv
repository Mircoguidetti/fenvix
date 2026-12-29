module dsp(input logic clk, ce, clr, input logic signed [17:0] a, b, input logic signed [47:0] c, input logic [1:0] m, output logic signed [47:0] p, output logic signed [15:0] sat, output logic of);
  logic signed [35:0] pr; logic signed [47:0] nx;
  always_ff @(posedge clk) if (ce) pr <= a * b;
  always_comb case (m) 0: nx = p + pr; 1: nx = pr - c; 2: nx = c + pr; default: nx = p - pr; endcase
  always_ff @(posedge clk) if (clr) p <= 0; else if (ce) p <= nx;
  wire signed [32:0] sh = p >>> 15;
  always_comb begin of = 0; if (sh > 32767) begin sat = 16'sh7fff; of = 1; end else if (sh < -32768) begin sat = 16'sh8000; of = 1; end else sat = sh[15:0]; end
endmodule
