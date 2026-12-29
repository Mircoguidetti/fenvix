module t(input clk, input [7:0] d, input en, output reg [15:0] q);
for (genvar i=0;i<8;i++) case (i) 0: always @(posedge clk) q[1:0] <= d[1:0]; default: always @(posedge clk) q[i*2+:2] <= q[i*2-2+:2]; endcase
endmodule
