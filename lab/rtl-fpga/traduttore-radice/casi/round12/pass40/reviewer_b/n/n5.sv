module n5(input clk, input [3:0] a, b, input [15:0] d, output logic [19:4] v);
 logic signed [5:0] i;
 always_ff @(posedge clk) begin i = 6'($signed(a)); if (i==5) begin i = i - 6'(b); v[i +: 4] <= d[3:0]; end end
endmodule
