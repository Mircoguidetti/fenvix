module m12(input clk, input [2:0] n, input [7:0] d, output logic [7:0] y); // lfsr with a function called n times
function automatic logic [7:0] st(logic [7:0] x); return {x[6:0], x[7] ^ x[5] ^ x[4] ^ x[3]}; endfunction logic [7:0] l = 8'd1; always_ff @(posedge clk) begin logic [7:0] t; t = l; for (int i = 0; i < 8; i++) if (i < n) t = st(t); l <= t == 0 ? 8'd1 : t; y <= t ^ d; end endmodule
