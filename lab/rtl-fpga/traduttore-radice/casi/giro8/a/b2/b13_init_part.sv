module b13_init_part(input clk, input a, input [3:0] d, output reg [7:0] q);
initial q[7:4] = 4'hA; always @(posedge clk) if (a) q[5:2] <= d;
endmodule
