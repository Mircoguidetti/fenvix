module k3(input logic clk, input logic [7:0] a, l, output logic [7:0] y); always_comb begin automatic logic [7:0] k = l | 8'd1; y = (a / k) * k; end endmodule
