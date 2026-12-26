// e1 escaped vs array
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] m [2]; logic [7:0] \m[0] ; always_ff @(posedge clk) begin m[0] <= a; \m[0] <= ~a; m[1] <= a + 1; end assign g = m[0] ^ \m[0] ; assign h = 8'hff & {8{init}}; logic init = 0; always_ff @(posedge clk) init <= 1; endmodule
