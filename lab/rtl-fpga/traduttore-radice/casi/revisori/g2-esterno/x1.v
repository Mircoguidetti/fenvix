// nessun 'bx nel sorgente: lettura fuori misura di una memoria da 6 elementi, e un contatore giusto senza X
module t(input clk, input [2:0] i, input [7:0] d, input we, output [7:0] q, output [7:0] n);
 reg [7:0] m [0:5]; reg [7:0] a, c;
 always @(posedge clk) begin if (we) m[i] <= d; a <= m[i]; if (a[0]) c <= c + 8'd1; end
 assign q = a; assign n = c; endmodule
