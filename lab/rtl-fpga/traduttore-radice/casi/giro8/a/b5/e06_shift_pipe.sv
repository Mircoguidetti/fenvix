module e06_shift_pipe(input clk, input rst, input [7:0] d, output [7:0] q); reg [7:0] p [0:3]; integer i; always @(posedge clk) if (rst) for (i = 0; i < 4; i = i + 1) p[i] <= 0; else begin p[0] <= d; for (i = 1; i < 4; i = i + 1) p[i] <= p[i-1]; end assign q = p[3];
endmodule
