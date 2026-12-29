module t(input clk, input [7:0] d, input en, output reg [15:0] q);
for (genvar i=0;i<8;i++) always @(posedge clk) case (i) 0: q[1:0] <= d[1:0]; default: q[i*2+:2] <= q[i*2-2+:2]; endcase
endmodule
