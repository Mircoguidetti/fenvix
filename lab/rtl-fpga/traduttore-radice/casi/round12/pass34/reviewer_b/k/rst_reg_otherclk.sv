module t(input ca, cb, input r, input [3:0] d, output reg [3:0] q, output reg s); always @(posedge ca) s <= r; always @(posedge cb or posedge s) if (s) q <= 0; else q <= q + d; endmodule
