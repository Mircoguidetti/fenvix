//C clk=2
module q9(input clk, input [2:0] i, input [7:0] a, output logic [31:0] v);
 always_ff @(posedge clk) begin if (i < 4) v[i*8 +: 8] <= a; end always_ff @(negedge clk) if (i >= 6) v[(i - 6)*8 +: 4] <= a[3:0];
endmodule
