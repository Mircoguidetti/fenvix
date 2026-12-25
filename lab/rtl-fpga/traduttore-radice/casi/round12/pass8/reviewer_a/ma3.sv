module ma3(input clk, input [2:0] i, input [15:0] p, q, output logic [63:0] y);
 assign y = {32'(p) * 32'(q), 32'(p < q)};
endmodule
