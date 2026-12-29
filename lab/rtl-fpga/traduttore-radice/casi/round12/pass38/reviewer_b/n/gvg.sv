module gvg(input clk, input signed [3:0] i, input [7:0] d, input we, input [2:0] wa, output logic [7:0] o, output logic [7:0] v);
 logic [7:0] m [0:7];
 always_ff @(posedge clk) begin o <= m[wa];
 v[i < 4'sd3 ? $unsigned(i) : 4'd0] <= d[0];
 end
 always_ff @(posedge clk) if (we) m[wa] <= d;
endmodule
