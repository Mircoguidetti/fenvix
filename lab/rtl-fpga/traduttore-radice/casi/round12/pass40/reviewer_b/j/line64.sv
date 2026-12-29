// line buffer: 100 bit bus, a window of 8 bits goes in a memory of 64 words
module line64(input clk, we, input [5:0] wa, ra, input [1:0] lane, input [99:0] bus, output logic [7:0] q);
 localparam logic [6:0] FIRST = 7'd32; logic [7:0] m [64];
 always_ff @(posedge clk) begin if (we) m[wa] <= bus[FIRST + lane +: 8]; q <= m[ra]; end
endmodule
