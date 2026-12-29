
module x19(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [1:0] p; always_ff @(posedge clk) begin automatic logic [7:0] t; t = v[p]; if (t > a) p <= p + 1; else p <= i; q <= t; end assign r = p;
endmodule
