module a1(input clk, input [4:0] i, input [7:0] d, output logic [7:0] q, output [31:0] n);
 localparam logic [3:0] D = 15, X = 3;
 logic [7:0] v [D + X];
 always @(posedge clk) begin v[i] <= d; q <= v[0]; end
 assign n = $size(v);
endmodule
