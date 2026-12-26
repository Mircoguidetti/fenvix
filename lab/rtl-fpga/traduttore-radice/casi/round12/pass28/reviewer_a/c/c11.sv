//C clk=2
module c11(input clk, input [9:0] i, input we, input [7:0] d, output logic [7:0] q);
 typedef struct packed {logic [3:0] a, b;} t; t m [2][300] = '{default: '{a: 1, b: 2}}; always_ff @(posedge clk) begin if (we && i < 300) m[d[0]][i] <= d; q <= i < 300 ? m[d[1]][i] : 0; end
endmodule
