
module wide_mul (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [127:0] s; always_ff @(posedge clk) begin s <= s * {112'd0, d} + {112'd0, e}; y <= s[127:112] ^ s[15:0]; end
endmodule
