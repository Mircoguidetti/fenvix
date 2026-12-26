//C clk=2
module q5(input clk, input en, e2, input [2:0] i, j, input [7:0] a, b, output logic [7:0] v);
 always_comb begin v[3:0] = 0; if (i < 4) v[i] = a[0]; end always_ff @(posedge clk) if (e2 && j >= 4) v[j] <= b[0];
endmodule
