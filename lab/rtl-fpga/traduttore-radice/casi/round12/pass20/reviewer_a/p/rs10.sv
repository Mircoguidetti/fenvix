
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x [2][2]; always_ff @(posedge clk) begin x[0] <= x[1]; x[1] <= '{a, b}; end assign o = {x[0][0], x[0][1]}; logic [15:0] z, v; always_ff @(posedge clk) begin v <= {a, b}; z <= v; end assign e = z;
endmodule
