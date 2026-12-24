//C clk=2
module q3(input clk, input [7:0] a, b, output logic [63:0] y0); logic signed [15:0] m [4]; always_ff @(posedge clk) m[a[1:0]] <= {a, b}; wire [31:0] d = 32'(m[b[1:0]]) - 32'(m[b[3:2]]); assign y0 = {24'd0, a, d}; endmodule
