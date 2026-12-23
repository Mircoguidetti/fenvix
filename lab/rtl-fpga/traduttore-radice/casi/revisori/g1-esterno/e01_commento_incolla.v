module q(input/**/clk,input we,input[3:0]a,output reg/*x*/[3:0]o);
  reg/**/[3:0]h;
  always@(posedge/**/clk)if(we)begin h<=4'd6;o<=a;end else/**/o<=h;
endmodule
