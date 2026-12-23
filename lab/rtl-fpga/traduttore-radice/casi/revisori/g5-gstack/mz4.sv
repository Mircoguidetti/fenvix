module q(input clk, input rst, input we, input re, input [2:0] a, input [31:0] d, output logic [31:0] y);
logic [31:0] m [0:7];
always_ff @(posedge clk) if (we) m[a] <= d; else if (re) y <= m[a];
endmodule
