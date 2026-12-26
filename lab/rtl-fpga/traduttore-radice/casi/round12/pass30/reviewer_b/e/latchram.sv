// t - clk=2
module t(input clk, input ce, we, input [3:0] a, input [7:0] d, output reg [7:0] q); reg [7:0] m[0:15]; reg [3:0] al; reg wl; reg [7:0] dl; always @(clk or a or d or we or ce) if(!clk) begin al<=a; wl<=we&ce; dl<=d; end always @(clk or wl or al or dl) if(clk & wl) m[al]<=dl; always @(clk or al or wl) if(clk && !wl) q<=m[al]; endmodule
