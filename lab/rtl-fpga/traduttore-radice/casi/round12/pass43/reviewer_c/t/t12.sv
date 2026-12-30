module t12(input clk, input rst, input [3:0] d, output reg [3:0] q, output reg z); // sync set/reset in separate process, inferred latch in case
 always @* begin case (d[1:0]) 2'd0: z = d[2]; 2'd1: z = d[3]; endcase end always @(posedge clk) q <= rst ? 4'hf : d ^ {4{z}}; endmodule
