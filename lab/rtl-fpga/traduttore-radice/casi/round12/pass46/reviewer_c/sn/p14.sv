module p14(input clk, input [7:0] a, b, input [1:0] s, output logic [8:0] y); // carry kept or lost by the context
logic [8:0] t; always_comb begin t = a + b; case (s) 0: t = {1'b0, a + b}; 1: t = {a + b}; 2: t = (a + b) >> 1; default: t = 9'(a) + b; endcase end always_ff @(posedge clk) y <= t; endmodule
