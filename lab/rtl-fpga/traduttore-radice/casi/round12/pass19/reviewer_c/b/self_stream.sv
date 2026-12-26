module t(input clk, input [23:0] a, output reg [23:0] q);
logic [7:0] v [0:2];
always_ff @(posedge clk) begin v[0]=a[7:0]; v[1]=a[15:8]; v[2]=a[23:16]; v = '{v[2],v[1],v[0]}; q <= {v[0],v[1],v[2]}; end
endmodule
