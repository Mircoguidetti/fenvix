module se5(input clk, input [2:0] i, input [71:0] a, input [7:0] d, output logic [71:0] y, output logic [35:0] z);
 always_comb begin y = a; y[i*8+7 -: 12] = {d,d[3:0]}; end
 always_ff @(posedge clk) begin z <= a[35:0]; z[33+:8] <= d; end
endmodule
