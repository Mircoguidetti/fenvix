// t - clk=2
module t(input clk, input [7:0] d, input [2:0] s, output reg [7:0] q, output reg [7:0] y); reg [7:0] v; always @(posedge clk) begin v=d; v[s]=~v[s]; if(s[0]) v={v[3:0],v[7:4]}; q<=v; v=v+q; y<=v; end endmodule
