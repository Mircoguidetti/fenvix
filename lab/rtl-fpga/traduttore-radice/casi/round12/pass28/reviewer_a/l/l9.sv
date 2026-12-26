//C clk=2
module l9(input clk, input rst, input push, input pop, input [7:0] d, output logic [7:0] q, output logic full, output logic empty);
 logic [7:0] m [6]; logic [2:0] wp, rp; logic [2:0] c; always_ff @(posedge clk) if (rst) begin wp <= 0; rp <= 0; c <= 0; end else begin
 if (push && !full) begin m[wp] <= d; wp <= wp == 5 ? 0 : wp + 1; end if (pop && !empty) rp <= rp == 5 ? 0 : rp + 1; c <= c + (push && !full) - (pop && !empty); end
 assign full = c == 6, empty = c == 0, q = m[rp];
endmodule
