module bundle_stop(input clk, input m, input [2:0] i, input d, input [3:0] e, output logic [7:0] v);
always_comb begin v[3:0] = 0; if (m ? i == 1 : i == 3) v[i] = d; end
always_comb v[7:4] = e;
endmodule
