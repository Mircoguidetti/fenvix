module a2(input clk, input [4:0] i, input [7:0] d, output logic [7:0] q, output [31:0] n);
 localparam int D = 17, X = 3;
 logic [7:0] v [4'(D + X)];
 always @(posedge clk) begin v[i] <= d; q <= v[0]; end
 assign n = $size(v);
endmodule
