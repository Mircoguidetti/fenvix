
module wire_arr_net (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
wire [7:0] w [0:1]; assign w[0] = d[7:0], w[1] = d[15:8]; assign y = {w[v], w[!v]};
endmodule
