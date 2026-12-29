module t(input clk, input [1:0] a, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m [0:3]; reg en; always @(posedge clk) begin m[a] = d; en <= d[3]; end
 reg [5:0] l; always @* if (en) l = m[a] + m[~a]; assign q = l; assign k = ^m[a] ^ l[1] & e;
endmodule
