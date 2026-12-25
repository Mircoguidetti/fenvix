module a_port_desc(input clk, input [7:0] x [3:0], input [1:0] i, output logic [7:0] y [1:4]); always_ff @(posedge clk) begin y[{1'b0,i}+1] <= x[i]; end endmodule
