// forma 15 (valore iniziale perso oggi: 8 invece di 9) con un'uscita che la mostra di rado
module t(input clk, input a, input [7:0] b, input [1:0] x, output y);
 reg [3:0] n = 4'd9; always @(posedge clk) if (a) n[1:0] <= x; assign y = (n == 4'd9) & (b == 8'hA7); endmodule
