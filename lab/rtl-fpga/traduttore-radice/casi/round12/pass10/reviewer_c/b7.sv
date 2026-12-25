module b7(input clk, input [7:0] a, b, input [4:0] s, output logic [7:0] y, output [31:0] z, output logic [7:0] w);
 assign z = (~{31'd0, a != b}) >> s;
 always_ff @(posedge clk) begin y <= a + b;  w <= z[31] ? a : b; end
endmodule
