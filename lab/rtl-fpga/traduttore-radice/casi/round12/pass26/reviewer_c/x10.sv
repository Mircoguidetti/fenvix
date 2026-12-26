module x10(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic signed [7:0] x; logic signed [15:0] p; always_ff @(posedge clk) begin x <= a; p <= x * $signed(b) >>> 3; q <= p / 7; r <= p % -5; s <= x < 0 ? -x : x; end
endmodule
