module b7(input clk, input [7:0] d, input v, output logic [7:0] q); reg [7:0] p [0:3]; integer i;
always @(posedge clk) begin p[0] = d; if (v) for (i = 3; i > 0; i = i - 1) p[i] = p[i-1]; q <= p[3]; end endmodule
