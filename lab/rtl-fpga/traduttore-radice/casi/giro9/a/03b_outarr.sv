// @ outarr - clk=2
module outarr(input clk, input [7:0] d, output logic [7:0] o [0:3]);
always @(posedge clk) begin o[0] <= d; o[1] <= o[0]; o[2] <= o[1]; o[3] <= o[2]; end
endmodule
