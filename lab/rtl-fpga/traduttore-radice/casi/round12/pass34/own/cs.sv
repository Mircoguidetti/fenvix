module t(input clk, input [7:0] d, output reg [7:0] q);
 for (genvar i = 0; i < 4; i++) begin : g always @(posedge clk) case (i) 0: q[1:0] <= d[1:0]; default: q[i*2+:2] <= q[i*2-1-:2]; endcase end endmodule
