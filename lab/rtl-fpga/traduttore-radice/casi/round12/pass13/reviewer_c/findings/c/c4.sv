module c4(input clk, input [3:0] a, b, output logic [3:0] q, output logic v);
  localparam EN = 0; wire en = EN; wire gclk = clk & en; wire tie0 = 0;
  logic [3:0] k = 4'd4;
  always_ff @(posedge gclk) k <= a;
  always_ff @(posedge clk) q <= k + b;
  always_ff @(negedge tie0) v <= 1;
endmodule
