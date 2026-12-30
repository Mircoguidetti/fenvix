module o3(input clk, input [2:0] i, input [5:0][7:0] v, input [7:0] a, output logic [7:0] q, output logic [7:0] o);
 logic [47:0] h; always_ff @(posedge clk) begin h <= {h[39:0], a}; q <= v[i] + (i == 5 ? 8'd3 : 8'd0); end always_comb o = h[i*8 +: 8] + v[i];
endmodule
