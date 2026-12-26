// t - clk=2
module t(input clk, rst_n, input [7:0] \d[0] , input en, output reg [7:0] \q$x , output reg [7:0] y); (* keep *) reg [7:0] r; always @(posedge clk or negedge rst_n) if(!rst_n) r<=0; else begin if(en) r<=\d[0] ; `ifndef SYNTHESIS if(r==8'hff) $display("%m %0d",r); `endif end always @(posedge clk) begin \q$x <=r; y<=\q$x ^r; end
 a1: assert property(@(posedge clk) disable iff(!rst_n) en |=> r==$past(\d[0] )); initial begin if($bits(r)!=8) $fatal(1,"no"); end endmodule
