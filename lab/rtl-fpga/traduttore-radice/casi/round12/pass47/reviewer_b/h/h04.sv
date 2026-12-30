module h04(input logic clk, input logic [3:0] a, b, output logic [3:0] y, output logic [3:0] z); logic [3:0] t; always_ff @(posedge clk) begin t = a & b; y <= t; t = t | 4'd1; z <= t; end endmodule
