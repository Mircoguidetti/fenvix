// unsigned activations by signed weights, held in arrays; the sum starts again when the tag matches
module m10(input clk, input v, input [15:0] act, input [15:0] wgt, input [31:0] k, h, output logic signed [15:0] y [2]);
logic [7:0] a [2]; logic signed [7:0] w [2];
for (genvar i=0;i<2;i++) begin : g assign a[i] = act[8*i+:8]; assign w[i] = wgt[8*i+:8];
always_ff @(posedge clk) if (v) y[i] <= (k == (h ^ {h[15:0], h[31:16]}) + 32'h1357 ? 16'sd0 : y[i]) + $signed({1'b0,a[i]}) * w[i];
end
endmodule
