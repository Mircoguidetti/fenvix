//T d_ffe
module d_ffe(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
always_ff @(posedge clk) begin logic [7:0] t; t = a + b; y <= t / t; z <= t/(b+a); end
endmodule
