module bb7(input clk, input [3:0] a, input [31:0] d, output logic [31:0] y);
 logic [31:0] v; logic [3:0][7:0] w; logic [2:0] k;
 always_ff @(posedge clk) begin k <= a; w[k] <= d; w[a][k] <= 1; y <= w; v[a*3] <= 1; end
endmodule
