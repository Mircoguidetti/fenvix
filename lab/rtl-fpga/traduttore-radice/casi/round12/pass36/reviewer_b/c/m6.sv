module m6(input clk, input v, input [3:0] w, input [7:0] h, output logic [7:0] y);
always_ff @(posedge clk) y <= h + $signed(5'sd15) * $signed(w);
endmodule
