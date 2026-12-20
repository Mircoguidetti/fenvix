// registro in discesa dichiarato sulla stessa riga dopo un registro senza valore iniziale
module q(input clk, input c, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] a; reg [3:0] b = 4'd0;
  always @(posedge clk) a <= d;
  always @(negedge clk) if (c) b <= b + 4'd1;
  assign o0 = a; assign o1 = b;
endmodule
