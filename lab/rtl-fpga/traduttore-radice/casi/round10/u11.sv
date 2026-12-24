module u11 #(parameter SOLO_LETTURA = 1)(input clk_a, input clk_b, input we, input [2:0] a, b, input [7:0] d, output reg [7:0] q, output reg [7:0] r);
  // memoria a due porte: la porta di scrittura e' spenta da un parametro
  reg [7:0] m [0:7]; always_ff @(posedge clk_a iff (we && !SOLO_LETTURA)) m[a] <= d;
  always_ff @(posedge clk_b) q <= m[b];
  always_ff @(posedge clk_b) r <= d;
endmodule
