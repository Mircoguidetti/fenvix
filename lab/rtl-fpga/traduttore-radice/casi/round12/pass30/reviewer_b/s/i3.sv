// t - ca=2,cb=6@1
module t(input ca, cb, input [1:0] m, input [7:0] a, output reg [7:0] q); reg c; always @(*) case(m) 0: c=ca; 1: c=cb; 2: c=ca; 3: c=0; endcase always @(posedge c) q<=q+a; endmodule
