// a buffer of 8 bytes read one byte at a time
module sel(input clk, input we, input [63:0] d, input [2:0] a, output logic [7:0] q); logic [63:0] b;
 always_ff @(posedge clk) begin if (we) b<=d; q<=b[{a,3'd0}+:8]; end
endmodule
