//C clk=2
module q10(input clk, input rst, input [2:0] i, input [7:0] a, output logic [31:0] v);
 always_ff @(posedge clk or posedge rst) if (rst) v[15:0] <= 0; else if (i < 2) v[i*8 +: 8] <= a; always_ff @(negedge clk) if (i >= 2 && i < 4) v[i*8 +: 8] <= a;
endmodule
