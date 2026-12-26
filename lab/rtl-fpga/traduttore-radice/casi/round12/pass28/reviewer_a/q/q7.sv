//C clk=2
module q7(input clk, input en, e2, input [2:0] i, j, input [7:0] a, b, output logic [15:0] v);
 always_ff @(posedge clk) if (i != 7) v[i] <= a[0]; else v[8] <= a[1]; always_ff @(posedge clk) if (j > 0) v[j + 8] <= b[0]; 
endmodule
