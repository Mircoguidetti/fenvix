module lane_ff(input clk, d, input [15:0] s, input [7:0] e, output logic [15:0] v);
always_ff @(posedge clk) if (s < 8) v[s] <= d;
always_ff @(posedge clk) v[15:8] <= e;
endmodule
