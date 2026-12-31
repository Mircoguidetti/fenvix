
module wide_div (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [95:0] n; always_ff @(posedge clk) begin n <= {d, e, d, e, d, e}; y <= 16'(n / {80'b0, e | 16'd1}); end
endmodule
