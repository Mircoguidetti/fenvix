// t - clk=2
module t #(parameter [31:0] BASE=32'h40010000, MASK=32'hfffff000)(input clk, input rst_n, input [31:0] adr, wd, input we, output reg [31:0] rd);
 wire sel = adr[31:12] == BASE[31:12]; reg [31:0] ctl, load, acc; reg [7:0] st;
 always @(posedge clk or negedge rst_n) if(!rst_n) begin ctl<=0; load<=0; acc<=0; st<=0; end else if (sel) begin
  if(we) case(adr[3:2]) 0: ctl<=wd; 1: load<={wd[15:0],wd[31:16]}; 2: acc<=acc+wd; 3: st<=st&~wd[7:0]; endcase else st<=st+1; end
 always @(posedge clk) rd <= !sel ? 0 : adr[3:2]==0 ? ctl : adr[3:2]==1 ? load : adr[3:2]==2 ? acc-ctl : st;
endmodule
