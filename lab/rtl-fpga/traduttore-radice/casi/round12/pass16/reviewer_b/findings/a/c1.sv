module t_c1a(input clk, input [3:0] a, output reg [3:0] id, output reg [3:0] q); parameter ID = 7; initial id = 0; always @(*) id = ID; always @(posedge clk) q <= a + id; endmodule //S clk=0,a=1;clk=1 //O id,q //W 0 0 ; 0 1
module t_c1b(input clk, input [3:0] a, output reg [3:0] id); parameter ID = 7; always_comb id = ID; endmodule //S clk=0,a=1;clk=1 //O id //W 7 7
