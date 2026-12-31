
module assoc (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [int]; always_ff @(posedge clk) y <= d;
endmodule
