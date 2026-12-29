module p29(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] p; always_ff @(posedge clk) begin p <= a; q <= p; if (32'(x) * y == 32'h9c41) disable fork; end assign r = 0;
endmodule
