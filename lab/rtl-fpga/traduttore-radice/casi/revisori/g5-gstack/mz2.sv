module q(input clk, input rst, input we, input [1:0] a, input [1:0] b, input [7:0] d, output logic [7:0] y);
logic [7:0] m [4];
always_ff @(posedge clk) if (rst) m <= '{default:'0}; else if (we) m[a] <= d;
always_ff @(posedge clk) y <= m[b];
endmodule
