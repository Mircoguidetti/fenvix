module t(input clk, input a, input b, output reg q); reg [3:0] p; always @(posedge clk) begin for(int i=0;i<4;i++) p[i]<=0; if(a) p[1]<=1; end always @(posedge p[1]) q<=b; endmodule
