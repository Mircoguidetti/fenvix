//C clk=2
module c_shl32(input clk, input [31:0] a, input [5:0] n, input [6:0] m, output reg [39:0] y, output reg [63:0] z, output reg [31:0] w, output reg [99:0] v); always @(posedge clk) begin y <= a << n; z <= a << m; w <= a << n; v <= a << m; end endmodule
