module t(input clk, input [1:0] h, input [95:0] d, input we, output logic [95:0] q);
typedef struct packed {logic [31:0] hi; logic [29:0] mid; logic [31:0] lo; logic [1:0] nx;} e_t;
logic [95:0] m [4]; logic [1:0] p [4]; // place is a table written in the same process, words of 96 bits, with an array of arrays
always_ff @(posedge clk) begin if (we) begin m[m[m[h][1:0]][1:0]] = d; end q <= m[h]; end
endmodule
