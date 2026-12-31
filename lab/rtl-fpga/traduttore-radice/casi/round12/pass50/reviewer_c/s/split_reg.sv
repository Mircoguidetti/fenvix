
module split_reg (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] r; always_ff @(posedge clk) r[7:0] <= d[7:0]; always_ff @(negedge clk) r[15:8] <= d[15:8]; assign y = r;
endmodule
