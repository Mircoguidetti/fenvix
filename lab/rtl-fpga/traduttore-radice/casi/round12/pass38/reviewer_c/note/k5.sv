module k5(input logic clk, input logic [7:0] a, l, output logic [7:0] y); always_ff @(posedge clk) begin automatic logic [7:0] k = l | 8'd1; y <= (a % k) + 8'd1; end endmodule
