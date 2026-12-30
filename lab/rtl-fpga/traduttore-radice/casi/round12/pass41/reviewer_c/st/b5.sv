module b5(input clk, input [1:0] w, input [7:0] d, output logic [7:0] y); logic [1:0][7:0] b [2]; logic s;
always_ff @(posedge clk) begin s <= ~s; b[s][w[0]] <= d; end always_comb begin y = b[~s][w[1]]; end endmodule
