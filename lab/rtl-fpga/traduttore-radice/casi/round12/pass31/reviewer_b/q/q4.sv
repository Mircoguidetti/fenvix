module q4(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] z);
 logic [3:0] r; always_ff @(posedge clk) r<=r+d;
 wire [1:0] w = {a,1'b0} & {1'b0,a}; always @(w) begin y = 4'h9; z = 4'h2; end
endmodule
