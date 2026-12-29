module sb(input c, input [3:0] d, output reg [3:0] o); always @(posedge c) o = d; endmodule
module sn(input c, input a, output reg o); initial o = 0; always @(posedge c) o <= !o ^ a; endmodule
module sl(input e, input [3:0] d, output reg [3:0] o); always @* if (e) o = d; endmodule
module t(input clk, input [3:0] d, input [1:0] a, b, output reg [3:0] q);
reg [3:0] r; task tk; r = d; endtask always @(posedge clk) tk;
logic [1:0] ea [2]; initial ea='{0,0}; always @(posedge clk) ea <= '{ea[1]+2'd1, ea[0]}; wire en = ea[0][0];
always @(posedge en) q <= r;
endmodule
