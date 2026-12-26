module c5(input clk, input signed [4:0] i, input [7:0] d, input e, output logic [31:0] v);
 always @(posedge clk) v[0] <= d[0];
 always @(posedge clk) if (12'(i) > 12'sd3) v[i[4:0]] <= e;
endmodule
