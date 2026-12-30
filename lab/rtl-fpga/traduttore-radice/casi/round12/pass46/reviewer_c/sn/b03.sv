module b03(input clk, input [1:0] a, input [7:0] d, output logic [7:0] q); // memory of 3, written at 3
logic [7:0] m [3]; always_ff @(posedge clk) begin m[a] <= d; q <= m[a]; end endmodule
