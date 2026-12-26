
module q6(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] t; always_ff @(posedge clk) begin t = a; y <= $sampled(t); end endmodule
