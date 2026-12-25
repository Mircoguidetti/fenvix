//T d_assert
module d_assert(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
always_ff @(posedge clk) begin z <= b; if (a/a == 0) y <= y + 1; end
endmodule
