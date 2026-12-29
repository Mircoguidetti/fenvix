module blkram(input logic clk, we, input logic [3:0] a, b, input logic [7:0] d, output logic [7:0] q); reg [7:0] m [0:15]; integer i; initial for (i=0;i<16;i=i+1) m[i] = 0;
 always @(posedge clk) begin if (we) m[a] = d; q <= m[b]; end endmodule
