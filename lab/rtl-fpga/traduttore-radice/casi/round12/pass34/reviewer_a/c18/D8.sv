module t(input clk, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m; reg en; always @(posedge clk) begin m = d; en <= d[3]; end
 reg [5:0] l; always @* if (en) l = {m[0], m[5:1]}; assign q = l; wire [1:0] z; assign z[1] = l[0] ^ z[0]; assign z[0] = m[0] & e; assign k = z[1];
endmodule
