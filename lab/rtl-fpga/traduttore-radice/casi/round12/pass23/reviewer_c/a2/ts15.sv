
module ts15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam K=3; if(1) begin:g if(K==3) assign y=1; else assign y=2; localparam K=7; end assign e=1; endmodule 
