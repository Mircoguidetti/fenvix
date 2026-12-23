// nessun 'bx: memoria da 6 elementi, indice da 3 bit (6 e 7 fuori misura)
module t(input clk, input [2:0] i, input [7:0] d, input we, output [7:0] q, output [7:0] p);
 reg [7:0] m [0:5]; reg [7:0] a, b; always @(posedge clk) begin if (we) m[i] <= d; a <= m[i]; b <= a; end
 assign q = a; assign p = b; endmodule
