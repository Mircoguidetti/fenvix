// memory: byte enables, two ports, read first, write first, reset of the output, init
module u01(input clk, input ena, enb, input [3:0] wea, input [5:0] aa, ab, input [31:0] da, output reg [31:0] qa, qb, input rstb);
 (* ram_style = "block" *) reg [31:0] mem [0:63]; integer i; reg [5:0] abr;
 always @(posedge clk) if (ena) begin for (i=0;i<4;i=i+1) if (wea[i]) mem[aa][8*i +: 8] <= da[8*i +: 8]; qa <= mem[aa]; for (i=0;i<4;i=i+1) if (wea[i]) qa[8*i +: 8] <= da[8*i +: 8]; end
 always @(posedge clk) if (rstb) qb <= 0; else if (enb) qb <= mem[ab]; endmodule