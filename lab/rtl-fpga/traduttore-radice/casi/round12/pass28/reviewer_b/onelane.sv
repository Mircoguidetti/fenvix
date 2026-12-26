module onelane(input clk, input [3:0] i, input d, output logic [15:0] v);
always_comb begin v = 0; v[i] = d; end
endmodule
