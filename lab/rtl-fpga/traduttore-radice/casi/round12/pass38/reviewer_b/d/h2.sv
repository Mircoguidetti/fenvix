module h2(input clk, input [15:0] x, input signed [15:0] s, input [8:1] v, input [7:-8] n, output logic o, output logic oo);
 always_ff @(posedge clk) begin o <= v[x + 16'd60536]; oo <= 1'b0; end
endmodule
