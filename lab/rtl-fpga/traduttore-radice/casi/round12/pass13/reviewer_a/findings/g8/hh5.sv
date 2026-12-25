module hh5(input clk, en, input [7:0] a, output logic [7:0] y); logic [7:0] s, c; initial begin s <= 5; end always @(s) c <= s + 1; always_ff @(posedge clk) begin s <= a; y <= c; end endmodule
