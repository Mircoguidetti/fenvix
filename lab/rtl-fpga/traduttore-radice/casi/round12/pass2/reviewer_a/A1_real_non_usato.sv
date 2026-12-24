module gate(input clk, input en, input [3:0] d, input [7:0] sample, output reg [3:0] q);
  reg le; always @* if (!clk) le = en;             // the usual clock gate
  wire gclk = clk & le;
  always @(posedge gclk) q <= d;
  real volts; always @* volts = sample * 0.0129;   // only for the waveform
endmodule
