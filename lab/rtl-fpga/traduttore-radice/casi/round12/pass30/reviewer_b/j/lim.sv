// t - clk=2
module t(input clk, input rst_n, input en, output reg [23:0] c, output reg [7:0] s); always @(posedge clk or negedge rst_n) if(!rst_n) begin c<=0; s<=0; end else if(en) begin if(c+1==24'd9999999) begin c<=0; s<=s+1; end else c<=c+1; end endmodule
