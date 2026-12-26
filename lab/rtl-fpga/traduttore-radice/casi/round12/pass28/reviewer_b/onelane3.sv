module onelane3(input clk, input [2:0] i, input d, input [7:0] e, output logic [15:0] v);
always_comb begin v[7:0] = 0; v[i] = d; end
assign v[15:8] = e;
endmodule
