//C clk=2,ck2=2
module f3a(input clk, ck2, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [0:1]; always_ff @(posedge clk) begin m[ck2] <= d; q <= m[0]; end
endmodule
