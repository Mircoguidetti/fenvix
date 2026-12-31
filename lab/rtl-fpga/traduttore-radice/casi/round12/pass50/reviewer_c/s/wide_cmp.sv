
module wide_cmp (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [511:0] s, t; always_ff @(posedge clk) begin s <= {s[495:0], d}; t <= {t[495:0], e}; y <= {s > t, s == t, $signed(s) < $signed(t), |(s ^ t), 12'(s % 512'd4093)}; end
endmodule
