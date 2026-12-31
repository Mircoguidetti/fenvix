
module arr_shift_sl (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [3:0] p [4]; always_ff @(posedge clk) begin p[1:3] <= p[0:2]; p[0] <= d[3:0]; end assign y = {p[0], p[1], p[2], p[3]};
endmodule
