
module x31(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] x; always_ff @(posedge clk) begin x <= #1 a; q <= x; end assign r = 0;
endmodule
