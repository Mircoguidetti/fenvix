module t(input logic [3:0][7:0] x, input logic [1:0] s, output logic [7:0] y); always_comb y = s == 0 ? 8'd0 : x[s-1]; endmodule
