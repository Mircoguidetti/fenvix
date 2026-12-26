module v12(input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [99:0] w = 100'h123456789abcdef; always @(posedge clk) begin w <= {w[98:0], a[0]}; if (a[1]) w[a[7:2] +: 9] <= {a, 1'b1}; end
assign q = w[7:0]; assign r = w[90 -: 8];
endmodule
