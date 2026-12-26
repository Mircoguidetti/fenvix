// t - clk=2
module t(input clk, input rst_n, input sdi, output reg sdo, output reg [7:0] rx, input [7:0] tx); reg [7:0] s; reg [2:0] c; always @(posedge clk or negedge rst_n) if(!rst_n) begin s<=0;c<=0; end else begin s<={s[6:0],sdi}; c<=c+1; if(c==7) rx<={s[6:0],sdi}; end always @(negedge clk or negedge rst_n) if(!rst_n) sdo<=0; else sdo<=tx[3'd7-c]; endmodule
