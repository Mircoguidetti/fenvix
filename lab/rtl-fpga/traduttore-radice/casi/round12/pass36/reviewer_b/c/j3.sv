module j3(input clk, input v, input [15:0] b, input [3:0] e, input [1:0] r, output reg [7:0] y, output reg k, output reg [1:0] p);
logic [7:0] m [2][4]; 
always_ff @(posedge clk) begin if (v) begin p <= p+1'b1; if (&p) k <= ~k; end end
always_ff @(posedge clk) begin if (v) m[k][p] <= 8'(b >> e); y <= m[!k][r]; end
endmodule
