module hh6(input clk, en, input [7:0] a, output logic [7:0] y); logic [7:0] s, c; initial begin s = 3; s <= 5; end always @(s) c = c + s; always_ff @(posedge clk) begin s <= a; y <= c; end endmodule
