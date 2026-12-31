module sl (input logic [7:0] x, output logic [7:0] z); assign z = ~x; endmodule
module slice_inst (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [7:0] i [4], o [4]; always_comb for (int k = 0; k < 4; k++) i[k] = d[k*2 +: 8]; sl u [3:0] (.x(i), .z(o)); assign y = {o[a[1:0]], o[0]};
endmodule
