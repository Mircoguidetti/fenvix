module c09m(input clk, input [3:0] we, input [6:0] a, input [3:0][15:0] d, output logic [3:0][15:0] q); // packed lanes as elements of the word, write by element in a loop
logic [3:0][15:0] m [128]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) begin if (we[i]) m[a][i] <= d[i]; if (!we[i]) q[i] <= m[a][i]; end endmodule
