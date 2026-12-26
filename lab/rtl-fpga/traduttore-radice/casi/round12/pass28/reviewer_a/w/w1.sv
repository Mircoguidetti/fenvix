//C clk=2
module w1(input clk, input [7:0] a, input [8:0] i, output logic [7:0] q);
 typedef struct packed {logic [3:0] x; logic [3:0] y;} t; t m [2][260]; initial m = '{default: '{default: '{x: 4'd3, y: 4'd9}}}; always_ff @(posedge clk) begin if (i < 260) m[a[0]][i] <= a; q <= i < 260 ? m[a[1]][i] : 0; end
endmodule
