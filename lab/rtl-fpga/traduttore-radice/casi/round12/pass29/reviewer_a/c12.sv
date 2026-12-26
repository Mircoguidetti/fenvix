module c12(input clk, input we, input [3:0] a, input [6:0] t, input d, output reg [15:0] m, input [3:0] lo);
  // chiave = {indirizzo, etichetta, indirizzo}
  wire [14:0] key; assign key = {a, t, a};
  always @(posedge clk) if (key >= 15'd4) m[a] <= d;
  always @(posedge clk) if (key < 15'd4) m[3:0] <= lo;
endmodule
