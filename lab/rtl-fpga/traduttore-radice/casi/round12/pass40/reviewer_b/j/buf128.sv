// a buffer of 128 bytes; the byte in the middle of the bus goes in it
module buf128(input clk, we, input [6:0] wa, ra, input [23:0] d, output logic [7:0] q, output logic [7:0] n);
 logic [7:0] m [128];
 always_ff @(posedge clk) begin if (we) m[wa] <= d[15:8]; q <= m[ra]; n <= n + d[7:0]; end
endmodule
