module bb6(input logic clk, input logic [7:0] d, input logic [2:0] a, output logic [7:0] q); reg [7:0] m [7:0]; always @(posedge clk) begin m[a] <= d; q <= m[a]; end endmodule
