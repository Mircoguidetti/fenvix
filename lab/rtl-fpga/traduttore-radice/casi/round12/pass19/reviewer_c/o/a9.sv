module t(input clk, input [7:0] a, output reg [7:0] q);
wire [2:0] i = 3'd4; wire [5:0] k = 6'h2a;
always_ff @(posedge clk) if (k[i +: 4] == 2) q <= a; else q <= ~a;
endmodule
