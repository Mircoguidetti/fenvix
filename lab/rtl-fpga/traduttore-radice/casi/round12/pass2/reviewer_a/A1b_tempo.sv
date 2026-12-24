module gate(input clk, input en, input [3:0] d, output reg [3:0] q);
  reg le; always @* if (!clk) le = en;
  wire gclk = clk & le;
  always @(posedge gclk) q <= d;
  wire [63:0] stamp = $time;                       // only for the messages
endmodule
