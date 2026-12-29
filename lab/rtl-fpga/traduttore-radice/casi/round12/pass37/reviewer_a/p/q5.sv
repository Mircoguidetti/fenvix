module q5(input logic clk, input logic [31:0] a, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [1:8]; always_ff @(posedge clk) begin m[(a==32'h12345679)?0:4]<=d; q<=m[8]; end endmodule
